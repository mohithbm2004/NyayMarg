import 'package:hive/hive.dart';

class MarketplaceResponse extends HiveObject {
  String lawyerName;
  String message;
  DateTime respondedAt;

  MarketplaceResponse({
    required this.lawyerName,
    required this.message,
    required this.respondedAt,
  });
}

class MarketplaceCase extends HiveObject {
  String caseId;
  String title;
  String description;
  String category;
  String postedBy;
  DateTime postedAt;
  List<MarketplaceResponse> responses;
  String status;

  MarketplaceCase({
    required this.caseId,
    required this.title,
    required this.description,
    required this.category,
    required this.postedBy,
    required this.postedAt,
    required this.responses,
    this.status = 'open',
  });
}

// ── Manual TypeAdapters ───────────────────────────────────────────────────────

class MarketplaceResponseAdapter extends TypeAdapter<MarketplaceResponse> {
  @override
  final int typeId = 1;

  @override
  MarketplaceResponse read(BinaryReader reader) {
    return MarketplaceResponse(
      lawyerName: reader.readString(),
      message: reader.readString(),
      respondedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, MarketplaceResponse obj) {
    writer.writeString(obj.lawyerName);
    writer.writeString(obj.message);
    writer.writeInt(obj.respondedAt.millisecondsSinceEpoch);
  }
}

class MarketplaceCaseAdapter extends TypeAdapter<MarketplaceCase> {
  @override
  final int typeId = 0;

  @override
  MarketplaceCase read(BinaryReader reader) {
    return MarketplaceCase(
      caseId: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      category: reader.readString(),
      postedBy: reader.readString(),
      postedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      responses: reader.readList().cast<MarketplaceResponse>(),
      status: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, MarketplaceCase obj) {
    writer.writeString(obj.caseId);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeString(obj.category);
    writer.writeString(obj.postedBy);
    writer.writeInt(obj.postedAt.millisecondsSinceEpoch);
    writer.writeList(obj.responses);
    writer.writeString(obj.status);
  }
}