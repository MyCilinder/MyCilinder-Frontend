import 'package:flutter/material.dart';
import '../models/video.dart';

class VideoProvider extends ChangeNotifier {
  final List<Video> _uploadedVideos = [];

  List<Video> get uploadedVideos => _uploadedVideos;

  void saveUploadedVideo(Video video) {
    _uploadedVideos.add(video);
    notifyListeners();
  }
}

