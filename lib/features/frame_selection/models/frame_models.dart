import 'package:flutter/material.dart';

class PhotoSlot {
  final double left;
  final double top;
  final double width;
  final double height;
  final bool isCircle;
  final BorderRadius? borderRadius;

  const PhotoSlot({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.isCircle = false,
    this.borderRadius,
  });
}

enum FrameOrientation { portrait, landscape }

enum FrameTag { general, independenceDay, ramadhan, eid, christmas, newYear }

FrameTag? activeEventTag(DateTime now) {
  if (now.month == 12 && now.day >= 1 && now.day <= 31) {
    return FrameTag.christmas;
  }
  if (now.month == 1 && now.day >= 1 && now.day <= 7) {
    return FrameTag.newYear;
  }
  if (now.month == 8 && now.day >= 1 && now.day <= 31) {
    return FrameTag.independenceDay;
  }
  return null;
}

class FrameModel {
  final String id;
  final String name;
  final String imageAsset;
  final FrameOrientation orientation;
  final FrameTag tag;
  final int slotCount;
  final List<PhotoSlot> photoPositions; // <-- Daftar koordinat lubang foto

  const FrameModel({
    required this.id,
    required this.name,
    required this.imageAsset,
    this.orientation = FrameOrientation.portrait,
    this.tag = FrameTag.general,
    required this.slotCount,
    required this.photoPositions,
  });
}
