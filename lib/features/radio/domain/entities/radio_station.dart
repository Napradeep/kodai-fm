import 'package:equatable/equatable.dart';

class RadioStation extends Equatable {
  final String id;
  final String title;
  final String url;
  final String? artUri;

  const RadioStation({
    required this.id,
    required this.title,
    required this.url,
    this.artUri,
  });

  @override
  List<Object?> get props => [id, title, url, artUri];
}
