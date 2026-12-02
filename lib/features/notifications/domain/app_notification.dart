class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.linkUrl,
    this.semanticCategory = 'info',
    this.actionRequired = false,
    this.actionStatus,
    this.entityType,
    this.entityId,
    this.entityStatus,
    this.entityStatusLabel,
    this.entityExists,
  });

  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;
  final String? linkUrl;
  final String semanticCategory;
  final bool actionRequired;
  final String? actionStatus;
  final String? entityType;
  final int? entityId;
  final String? entityStatus;
  final String? entityStatusLabel;
  final bool? entityExists;

  bool get isActionPending => actionRequired && actionStatus == 'pending';

  AppNotification copyWith({bool? isRead, String? actionStatus}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      linkUrl: linkUrl,
      semanticCategory: semanticCategory,
      actionRequired: actionRequired,
      actionStatus: actionStatus ?? this.actionStatus,
      entityType: entityType,
      entityId: entityId,
      entityStatus: entityStatus,
      entityStatusLabel: entityStatusLabel,
      entityExists: entityExists,
    );
  }
}
