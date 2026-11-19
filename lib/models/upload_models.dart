class CreateUploadRequest {
  final String title;
  final String? description;
  final String fileName;
  final String contentType;
  final int sizeBytes;
  final int? durationSeconds;

  const CreateUploadRequest({
    required this.title,
    this.description,
    required this.fileName,
    required this.contentType,
    required this.sizeBytes,
    this.durationSeconds,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'title': title,
      'fileName': fileName,
      'contentType': contentType,
      'sizeBytes': sizeBytes,
    };
    if (description != null && description!.isNotEmpty) {
      map['description'] = description;
    }
    if (durationSeconds != null && durationSeconds! > 0) {
      map['durationSeconds'] = durationSeconds;
    }
    return map;
  }
}

class UploadPartUrl {
  final int partNumber;
  final String url;

  const UploadPartUrl({
    required this.partNumber,
    required this.url,
  });

  factory UploadPartUrl.fromJson(Map<String, dynamic> json) {
    return UploadPartUrl(
      partNumber: (json['partNumber'] as num?)?.toInt() ?? 1,
      url: json['url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'partNumber': partNumber,
    'url': url,
  };
}

class UploadInstructions {
  final String videoId;
  final String method; // 'PUT' or 'MULTIPART'
  final String? uploadUrl; // for Single PUT
  final Map<String, String>? requiredHeaders; // for Single PUT
  final int? partSizeBytes; // for Multipart
  final List<UploadPartUrl> parts; // for Multipart
  final DateTime expiresAt;

  const UploadInstructions({
    required this.videoId,
    required this.method,
    this.uploadUrl,
    this.requiredHeaders,
    this.partSizeBytes,
    this.parts = const [],
    required this.expiresAt,
  });

  factory UploadInstructions.fromJson(Map<String, dynamic> json) {
    final methodStr = json['method'] as String? ?? 'PUT';
    final rawParts = json['parts'] as List<dynamic>? ?? [];
    final parsedParts = rawParts
        .map((e) => UploadPartUrl.fromJson(e as Map<String, dynamic>))
        .toList();

    Map<String, String>? headers;
    if (json['requiredHeaders'] is Map) {
      headers = (json['requiredHeaders'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value.toString()),
      );
    }

    return UploadInstructions(
      videoId: json['videoId'] as String? ?? '',
      method: methodStr,
      uploadUrl: json['uploadUrl'] as String?,
      requiredHeaders: headers,
      partSizeBytes: (json['partSizeBytes'] as num?)?.toInt(),
      parts: parsedParts,
      expiresAt: json['expiresAt'] != null
          ? (DateTime.tryParse(json['expiresAt'] as String) ??
              DateTime.now().add(const Duration(minutes: 15)))
          : DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  bool get isMultipart => method == 'MULTIPART';
  bool get isSinglePut => method == 'PUT';
  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class CompletedPart {
  final int partNumber;
  final String eTag;

  const CompletedPart({
    required this.partNumber,
    required this.eTag,
  });

  Map<String, dynamic> toJson() => {
    'partNumber': partNumber,
    'eTag': eTag,
  };
}

class CompleteMultipartRequest {
  final List<CompletedPart> parts;

  const CompleteMultipartRequest({required this.parts});

  Map<String, dynamic> toJson() => {
    'parts': parts.map((e) => e.toJson()).toList(),
  };
}

class RefreshUploadUrlsRequest {
  final List<int>? partNumbers;

  const RefreshUploadUrlsRequest({this.partNumbers});

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (partNumbers != null && partNumbers!.isNotEmpty) {
      map['partNumbers'] = partNumbers;
    }
    return map;
  }
}
