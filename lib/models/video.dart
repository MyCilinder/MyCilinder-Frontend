class Video {
  final String title;
  final String description;
  final String channel;
  final String videoUrl;
  final String thumbnailUrl;
  final int views;
  final String time;
  final int likes;

  Video({
    required this.title,
    required this.description,
    this.channel = 'Mi canal',
    this.videoUrl = '',
    this.thumbnailUrl = '',
    this.views = 0,
    this.time = 'Recién subido',
    this.likes = 0,
  });
}

