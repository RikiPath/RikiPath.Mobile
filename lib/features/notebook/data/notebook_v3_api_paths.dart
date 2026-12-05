abstract final class NotebookV3ApiPaths {
  static const String tree = '/api/Notebook/tree';
  static const String folders = '/api/Notebook/folders';
  static String folder(int folderId) => '/api/Notebook/folders/$folderId';
  static const String files = '/api/Notebook/files';
  static String file(int fileId) => '/api/Notebook/files/$fileId';
  static const String pages = '/api/Notebook/pages';
  static String page(int pageId) => '/api/Notebook/pages/$pageId';
  static String pageFavorite(int pageId) =>
      '/api/Notebook/pages/$pageId/favorite';
  static const String favoritePages = '/api/Notebook/pages/favorites';
  static const String savedItems = '/api/Notebook/saved-items';
  static const String search = '/api/Notebook/search';
  static const String quickSave = '/api/Notebook/quick-save';
  static const String entries = '/api/Notebook/entries';
  static String entry(int noteEntryId) => '/api/Notebook/entries/$noteEntryId';
  static String entryEnrollSrs(int noteEntryId) =>
      '/api/Notebook/entries/$noteEntryId/srs';
}
