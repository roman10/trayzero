package app.cleartray

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.FileNotFoundException
import java.io.FileOutputStream
import java.util.UUID
import java.util.concurrent.Executors

/**
 * Device-sync folder transport (ADR 0020). The handle is the tree URI granted
 * by [FolderBackupChannel]'s `chooseFolder`; this channel never opens a picker.
 */
class SyncFolderChannel(context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.cleartray/sync_folder")
    private val storage = SyncFolderStorage(context.applicationContext)
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method !in setOf("list", "read", "write", "delete", "release")) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val handle = call.argument<String>("handle")
            val folder = call.argument<String>("folder")
            val path = call.argument<String>("path")
            val bytes = call.argument<ByteArray>("bytes")
            worker.execute {
                try {
                    if (handle == null) throw SyncFolderError("unavailable", "Missing folder handle")
                    val tree = Uri.parse(handle)
                    val value: Any? = when (call.method) {
                        "list" -> storage.list(tree, folder ?: throw SyncFolderError("path", "Missing folder"))
                        "read" -> storage.read(tree, path ?: throw SyncFolderError("path", "Missing path"))
                        "write" -> {
                            if (bytes == null) throw SyncFolderError("io", "Missing bytes")
                            storage.write(tree, path ?: throw SyncFolderError("path", "Missing path"), bytes)
                            null
                        }
                        "delete" -> {
                            storage.delete(tree, path ?: throw SyncFolderError("path", "Missing path"))
                            null
                        }
                        else -> {
                            // The persisted grant is released by the folder
                            // picker's channel; only forget cached ids here.
                            storage.forget()
                            null
                        }
                    }
                    main.post { result.success(value) }
                } catch (e: SyncFolderError) {
                    main.post { result.error(e.code, e.message, null) }
                } catch (e: SecurityException) {
                    main.post { result.error("unavailable", e.message, null) }
                } catch (e: Exception) {
                    main.post { result.error("io", e.message ?: e.toString(), null) }
                }
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }
}

/** [code] is the FlutterError code: "path", "unavailable" or "io". */
class SyncFolderError(val code: String, message: String) : Exception(message)

/** Relative '/'-separated sync paths. Pure, so it can be unit-tested off-device. */
object SyncFolderPaths {
    private val SEGMENT = Regex("^[A-Za-z0-9][A-Za-z0-9._-]*$")

    /** Segments of [path]; "" is the tree root only when [allowRoot]. */
    fun segments(path: String, allowRoot: Boolean): List<String> {
        if (path.isEmpty()) {
            if (allowRoot) return emptyList()
            throw SyncFolderError("path", "Empty path")
        }
        val parts = path.split('/')
        for (part in parts) {
            if (!SEGMENT.matches(part)) throw SyncFolderError("path", "Invalid path: $path")
        }
        return parts
    }
}

/**
 * SAF document work for the sync folder. Not thread-safe: the channel calls it
 * only from its single worker thread.
 *
 * Document ids are cached by (tree, relative path) so a lookup in a folder of
 * thousands of segment files does not re-list it. Any failure drops the cache;
 * an operation that hit a stale cached id is retried once uncached.
 */
class SyncFolderStorage(private val context: Context) {
    private val resolver get() = context.contentResolver
    private val cache = HashMap<String, String>()

    /** Drops every cached document id, when a folder is no longer used. */
    fun forget() = cache.clear()
    private var usedCache = false

    private class StaleCache : Exception()

    fun list(tree: Uri, folder: String): List<String> {
        val segments = SyncFolderPaths.segments(folder, allowRoot = true)
        checkGrant(tree, write = false)
        return attempt { useCache ->
            val id = if (segments.isEmpty()) rootId(tree) else resolve(tree, segments, useCache)
            if (id == null) {
                emptyList()
            } else {
                val children = queryChildren(tree, id, folder)
                    ?: if (usedCache) throw StaleCache() else emptyMap()
                children.keys.filter { !it.startsWith(".") }
            }
        }
    }

    fun read(tree: Uri, path: String): ByteArray? {
        val segments = SyncFolderPaths.segments(path, allowRoot = false)
        checkGrant(tree, write = false)
        return attempt { useCache ->
            val id = resolve(tree, segments, useCache) ?: return@attempt null
            try {
                val stream = resolver.openInputStream(DocumentsContract.buildDocumentUriUsingTree(tree, id))
                    ?: throw SyncFolderError("io", "Cannot open $path")
                stream.use { it.readBytes() }
            } catch (e: FileNotFoundException) {
                if (usedCache) throw StaleCache()
                null
            }
        }
    }

    fun write(tree: Uri, path: String, bytes: ByteArray) {
        val segments = SyncFolderPaths.segments(path, allowRoot = false)
        checkGrant(tree, write = true)
        attempt { useCache -> writeOnce(tree, path, segments, bytes, useCache) }
    }

    fun delete(tree: Uri, path: String) {
        val segments = SyncFolderPaths.segments(path, allowRoot = false)
        checkGrant(tree, write = true)
        attempt { useCache ->
            val id = resolve(tree, segments, useCache)
            if (id != null) {
                val uri = DocumentsContract.buildDocumentUriUsingTree(tree, id)
                val deleted = try {
                    DocumentsContract.deleteDocument(resolver, uri)
                } catch (_: FileNotFoundException) {
                    false
                }
                if (!deleted && exists(tree, id)) throw SyncFolderError("io", "Cannot delete $path")
            }
            dropCache(tree, path)
        }
    }

    private fun writeOnce(tree: Uri, path: String, segments: List<String>, bytes: ByteArray, useCache: Boolean) {
        val name = segments.last()
        val parentPath = segments.dropLast(1).joinToString("/")
        val parentId = ensureFolders(tree, segments.dropLast(1), useCache)
        val parent = DocumentsContract.buildDocumentUriUsingTree(tree, parentId)
        val partialName = ".$name.${UUID.randomUUID().toString().replace("-", "").take(12)}.partial"
        var pending: Uri? = try {
            DocumentsContract.createDocument(resolver, parent, "application/octet-stream", partialName)
        } catch (e: FileNotFoundException) {
            if (usedCache) throw StaleCache()
            throw e
        } ?: if (usedCache) throw StaleCache() else throw SyncFolderError("io", "Cannot create $path")
        try {
            resolver.openOutputStream(pending!!, "w")?.use { stream ->
                stream.write(bytes)
                stream.flush()
                (stream as? FileOutputStream)?.fd?.sync()
            } ?: throw SyncFolderError("io", "Cannot write $path")
            // Move the published file aside instead of deleting it first, so a
            // failed rename never loses it: it is restored, and only removed
            // once the new file is in place.
            val targetId = lookupChild(tree, parentPath, parentId, name, useCache)
            var aside: Uri? = null
            if (targetId != null) {
                val target = DocumentsContract.buildDocumentUriUsingTree(tree, targetId)
                aside = try {
                    DocumentsContract.renameDocument(resolver, target, "$partialName.old")
                } catch (_: FileNotFoundException) {
                    null
                }
                if (aside == null && exists(tree, targetId)) {
                    throw SyncFolderError("io", "Cannot replace $path")
                }
                dropCache(tree, path)
            }
            val renamed = try {
                DocumentsContract.renameDocument(resolver, pending!!, name)
                    ?: throw SyncFolderError("io", "The folder provider cannot publish $path")
            } catch (e: Exception) {
                aside?.let {
                    try { DocumentsContract.renameDocument(resolver, it, name) } catch (_: Exception) {}
                }
                throw e
            }
            pending = renamed
            val published = displayName(renamed)
            if (published != name) {
                aside?.let {
                    try { DocumentsContract.deleteDocument(resolver, renamed) } catch (_: Exception) {}
                    pending = null
                    try { DocumentsContract.renameDocument(resolver, it, name) } catch (_: Exception) {}
                }
                throw SyncFolderError("io", "The folder provider published $path as $published")
            }
            pending = null
            cache[key(tree, path)] = DocumentsContract.getDocumentId(renamed)
            aside?.let { try { DocumentsContract.deleteDocument(resolver, it) } catch (_: Exception) {} }
        } finally {
            pending?.let { try { DocumentsContract.deleteDocument(resolver, it) } catch (_: Exception) {} }
        }
    }

    /** Runs [block] using cached ids, then once uncached if a cached id was stale. */
    private fun <T> attempt(block: (useCache: Boolean) -> T): T {
        try {
            usedCache = false
            return block(true)
        } catch (_: StaleCache) {
            cache.clear()
        } catch (e: Exception) {
            cache.clear()
            throw e
        }
        try {
            usedCache = false
            return block(false)
        } catch (e: Exception) {
            cache.clear()
            throw e
        }
    }

    private fun checkGrant(tree: Uri, write: Boolean) {
        if (!DocumentsContract.isTreeUri(tree)) throw SyncFolderError("unavailable", "Not a folder handle")
        val granted = resolver.persistedUriPermissions.any {
            it.uri == tree && it.isReadPermission && (!write || it.isWritePermission)
        }
        if (!granted) throw SyncFolderError("unavailable", "Folder access was revoked")
    }

    private fun rootId(tree: Uri): String = DocumentsContract.getTreeDocumentId(tree)

    /** Document id of [segments], or null when it does not exist. */
    private fun resolve(tree: Uri, segments: List<String>, useCache: Boolean): String? {
        var id = rootId(tree)
        for (i in segments.indices) {
            id = lookupChild(tree, segments.take(i).joinToString("/"), id, segments[i], useCache)
                ?: return null
        }
        return id
    }

    /** Like [resolve], creating missing folders. Returns the deepest folder's id. */
    private fun ensureFolders(tree: Uri, segments: List<String>, useCache: Boolean): String {
        var id = rootId(tree)
        for (i in segments.indices) {
            val parentPath = segments.take(i).joinToString("/")
            id = lookupChild(tree, parentPath, id, segments[i], useCache)
                ?: createFolder(tree, parentPath, id, segments[i])
        }
        return id
    }

    private fun createFolder(tree: Uri, parentPath: String, parentId: String, name: String): String {
        val created = try {
            DocumentsContract.createDocument(resolver,
                DocumentsContract.buildDocumentUriUsingTree(tree, parentId), Document.MIME_TYPE_DIR, name)
        } catch (e: FileNotFoundException) {
            if (usedCache) throw StaleCache()
            throw e
        } ?: if (usedCache) throw StaleCache() else throw SyncFolderError("io", "Cannot create folder $name")
        val actual = displayName(created)
        if (actual != name) {
            try { DocumentsContract.deleteDocument(resolver, created) } catch (_: Exception) {}
            throw SyncFolderError("io", "The folder provider created $name as $actual")
        }
        val id = DocumentsContract.getDocumentId(created)
        cache[key(tree, join(parentPath, name))] = id
        return id
    }

    /**
     * Id of [name] inside the folder [parentId] (at [parentPath]), or null.
     * A cache miss lists the parent once and caches every child it saw.
     */
    private fun lookupChild(tree: Uri, parentPath: String, parentId: String, name: String,
                            useCache: Boolean): String? {
        val path = join(parentPath, name)
        if (useCache) {
            cache[key(tree, path)]?.let {
                usedCache = true
                return it
            }
        }
        val children = queryChildren(tree, parentId, parentPath)
            ?: if (usedCache) throw StaleCache() else return null
        return children[name]
    }

    /**
     * Direct children of [folderId] by display name, one query. Null when the
     * folder is gone; a missing tree root means the grant is unusable.
     */
    private fun queryChildren(tree: Uri, folderId: String, folderPath: String): Map<String, String>? {
        val isRoot = folderId == rootId(tree)
        val uri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, folderId)
        val cursor = try {
            resolver.query(uri, arrayOf(Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME,
                Document.COLUMN_MIME_TYPE), null, null, null)
        } catch (e: FileNotFoundException) {
            null
        }
        if (cursor == null) {
            if (isRoot) throw SyncFolderError("unavailable", "The sync folder is missing")
            return null
        }
        val children = LinkedHashMap<String, String>()
        cursor.use {
            while (it.moveToNext()) {
                val id = it.getString(0) ?: continue
                val name = it.getString(1) ?: continue
                if (children.containsKey(name)) continue
                children[name] = id
                cache[key(tree, join(folderPath, name))] = id
            }
        }
        return children
    }

    private fun displayName(document: Uri): String? = try {
        resolver.query(document, arrayOf(Document.COLUMN_DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }
    } catch (_: FileNotFoundException) {
        null
    }

    private fun exists(tree: Uri, id: String): Boolean =
        displayName(DocumentsContract.buildDocumentUriUsingTree(tree, id)) != null

    private fun dropCache(tree: Uri, path: String) {
        val exact = key(tree, path)
        val prefix = "$exact/"
        cache.keys.removeAll { it == exact || it.startsWith(prefix) }
    }

    private fun key(tree: Uri, path: String) = "$tree\n$path"

    private fun join(parent: String, name: String) = if (parent.isEmpty()) name else "$parent/$name"
}
