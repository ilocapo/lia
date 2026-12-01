import 'package:flutter/material.dart';

/// The photos of the app. For now these are stand-ins (see docs/PHOTOS.md);
/// the real ones replace the files with the same names.
///
/// Rules (brand book, "Photos") : hands, objects, places. Never a child's
/// face, even blurred or in profile, never a full name.
enum LiaPhoto {
  ecole('ecole', Alignment.center),
  sandales('sandales', Alignment.center),
  vetements('vetements', Alignment.bottomCenter),
  tissus('tissus', Alignment.center),
  collecte('collecte', Alignment.bottomCenter),
  ganvie('ganvie', Alignment.center),
  poteries('poteries', Alignment.center),
  tableau('tableau', Alignment.center);

  const LiaPhoto(this.file, this.focus);

  final String file;

  /// Which part stays visible when the photo is cropped to fit.
  final Alignment focus;

  String get asset => 'assets/photos/$file.webp';

  static LiaPhoto? fromName(String? name) {
    for (final p in values) {
      if (p.name == name) return p;
    }
    return null;
  }
}

/// A photo that fills its box (cropped, never stretched).
class LiaPhotoView extends StatelessWidget {
  const LiaPhotoView(this.photo, {super.key, this.semanticLabel});

  final LiaPhoto photo;

  /// Read by screen readers. Null: the photo is decoration.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      photo.asset,
      package: 'lia_core',
      fit: BoxFit.cover,
      alignment: photo.focus,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: image)
        : Semantics(image: true, label: semanticLabel, child: image);
  }
}
