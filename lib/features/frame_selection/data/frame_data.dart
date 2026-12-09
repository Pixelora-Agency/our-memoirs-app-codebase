import 'package:flutter/material.dart';

import '../models/frame_models.dart';

final List<FrameModel> dataFrames = [
  // 1. Classic Dark Lace (3 Slot Vertikal)
  const FrameModel(
    id: 'frame_01',
    name: 'Classic Dark Lace 3-Grid',
    imageAsset: 'assets/images/frames/1.png',
    tag: FrameTag.general,
    slotCount: 3,
    photoPositions: [
      PhotoSlot(left: 400, top: 50, width: 610, height: 500),
      PhotoSlot(left: 400, top: 600, width: 610, height: 500),
      PhotoSlot(left: 400, top: 1110, width: 610, height: 500),
    ],
  ),

  // 2. Vintage Book Style (1 Atas, 4 Bawah/2x2 = 5 Slot)[cite: 6]
  const FrameModel(
    id: 'frame_02',
    name: 'Vintage Book Style',
    imageAsset: 'assets/images/frames/2.png',
    tag: FrameTag.general,
    slotCount: 5,
    photoPositions: [
      PhotoSlot(left: 140, top: 85, width: 1020, height: 710), // Atas besar
      PhotoSlot(
        left: 140,
        top: 800,
        width: 500,
        height: 400,
      ), // Bawah kiri-atas
      PhotoSlot(
        left: 620,
        top: 800,
        width: 500,
        height: 400,
      ), // Bawah kanan-atas
      PhotoSlot(
        left: 140,
        top: 1210,
        width: 500,
        height: 400,
      ), // Bawah kiri-bawah
      PhotoSlot(
        left: 620,
        top: 1210,
        width: 500,
        height: 400,
      ), // Bawah kanan-bawah
    ],
  ),

  // 3. Red Floral Lace (3 Slot Vertikal)[cite: 7]
  const FrameModel(
    id: 'frame_03',
    name: 'Red Floral Lace',
    imageAsset: 'assets/images/frames/3.png',
    tag: FrameTag.general,
    slotCount: 3,
    photoPositions: [
      PhotoSlot(left: 410, top: 50, width: 610, height: 510),
      PhotoSlot(left: 410, top: 600, width: 610, height: 510),
      PhotoSlot(left: 410, top: 1120, width: 610, height: 510),
    ],
  ),

  // 4. Pink Ribbon Dot (1 Kotak Atas, 3 Lingkaran Bawah = 4 Slot)[cite: 4]
  const FrameModel(
    id: 'frame_04',
    name: 'Pink Ribbon Dot - Packed',
    imageAsset: 'assets/images/frames/4.png',
    tag: FrameTag.general,
    slotCount: 4,
    photoPositions: [
      PhotoSlot(left: 380, top: 390, width: 450, height: 450), // Kotak atas
      PhotoSlot(
        left: 60,
        top: 1080,
        width: 350,
        height: 350,
        isCircle: true,
      ), // Bulat 1
      PhotoSlot(
        left: 420,
        top: 1080,
        width: 350,
        height: 350,
        isCircle: true,
      ), // Bulat 2
      PhotoSlot(
        left: 780,
        top: 1080,
        width: 350,
        height: 350,
        isCircle: true,
      ), // Bulat 3
    ],
  ),

  // 5. Love Letter Vintage (1 Atas Besar, 2 Bawah Vertikal = 3 Slot)[cite: 9]
  const FrameModel(
    id: 'frame_05',
    name: 'Love Letter Vintage - Packed',
    imageAsset: 'assets/images/frames/5.png',
    tag: FrameTag.general,
    slotCount: 3,
    photoPositions: [
      PhotoSlot(left: 45, top: 45, width: 1150, height: 710), // Atas besar
      PhotoSlot(left: 680, top: 1010, width: 440, height: 360), // Bawah kanan 1
      PhotoSlot(left: 680, top: 1350, width: 440, height: 360), // Bawah kanan 2
    ],
  ),

  // 6. Soft Pink Blossom (1 Atas Besar, 4 Bawah/2x2 = 5 Slot)[cite: 1]
  const FrameModel(
    id: 'frame_06',
    name: 'Soft Pink Blossom - Packed',
    imageAsset: 'assets/images/frames/6.png',
    tag: FrameTag.general,
    slotCount: 5,
    photoPositions: [
      PhotoSlot(left: 45, top: 45, width: 1150, height: 810), // Atas besar
      PhotoSlot(left: 525, top: 1110, width: 280, height: 300), // Bawah grid 1
      PhotoSlot(left: 825, top: 1110, width: 280, height: 300), // Bawah grid 2
      PhotoSlot(left: 525, top: 1395, width: 280, height: 300), // Bawah grid 3
      PhotoSlot(left: 825, top: 1395, width: 280, height: 300), // Bawah grid 4
    ],
  ),

  // 7. Minimalist Monotone / Newspaper (1 Atas-Kanan, 2 Bawah-Kiri = 3 Slot)[cite: 2]
  const FrameModel(
    id: 'frame_07',
    name: 'Minimalist Monotone - Packed',
    imageAsset: 'assets/images/frames/7.png',
    tag: FrameTag.general,
    slotCount: 5,
    photoPositions: [
      PhotoSlot(left: 610, top: 580, width: 580, height: 400),
      PhotoSlot(left: 610, top: 920, width: 580, height: 400), // Atas kanan
      PhotoSlot(left: 55, top: 1170, width: 240, height: 190),
      PhotoSlot(left: 300, top: 1170, width: 240, height: 190),
      PhotoSlot(left: 60, top: 1365, width: 500, height: 300), // Bawah kiri 2
    ],
  ),

  // 8. Retro Polaroid Grid / Folder (1 Atas-Kanan, 6 Bawah/3x2 = 7 Slot)[cite: 3]
  const FrameModel(
    id: 'frame_08',
    name: 'Retro Polaroid Grid - Packed',
    imageAsset: 'assets/images/frames/8.png',
    tag: FrameTag.general,
    slotCount: 8,
    photoPositions: [
      PhotoSlot(left: 575, top: 300, width: 500, height: 550),
      PhotoSlot(left: 40, top: 700, width: 280, height: 280), // Atas kanan
      // Baris 1 Bawah (3 slot)
      PhotoSlot(left: 70, top: 1020, width: 320, height: 320),
      PhotoSlot(left: 400, top: 1020, width: 320, height: 320),
      PhotoSlot(left: 720, top: 1020, width: 320, height: 320),
      // Baris 2 Bawah (3 slot)
      PhotoSlot(left: 70, top: 1350, width: 320, height: 320),
      PhotoSlot(left: 400, top: 1350, width: 320, height: 320),
      PhotoSlot(left: 720, top: 1350, width: 320, height: 320),
    ],
  ),

  // 9. Golden Hour Aesthetic (4 Grid Atas, 1 Bawah Besar = 5 Slot)[cite: 4]
  const FrameModel(
    id: 'frame_09',
    name: 'Golden Hour Aesthetic - Packed',
    imageAsset: 'assets/images/frames/9.png',
    tag: FrameTag.general,
    slotCount: 5,
    photoPositions: [
      // 4 Grid Atas (2x2)
      PhotoSlot(left: 230, top: 270, width: 365, height: 235),
      PhotoSlot(left: 600, top: 270, width: 365, height: 235),
      PhotoSlot(left: 230, top: 490, width: 365, height: 235),
      PhotoSlot(left: 600, top: 490, width: 365, height: 235),
      // 1 Bawah Besar
      PhotoSlot(left: 170, top: 860, width: 420, height: 450),
    ],
  ),

  const FrameModel(
    id: 'frame_10',
    name: 'La Galerie des Instants',
    imageAsset: 'assets/images/frames/10.png',
    orientation: FrameOrientation.landscape,
    tag: FrameTag.general,
    slotCount: 5,
    photoPositions: [
      // Kiri atas
      PhotoSlot(left: 80, top: 70, width: 550, height: 450),
      // Tengah atas
      PhotoSlot(left: 660, top: 70, width: 550, height: 450),
      // Kiri bawah
      PhotoSlot(left: 80, top: 500, width: 550, height: 450),
      // Tengah bawah
      PhotoSlot(left: 660, top: 500, width: 550, height: 450),
      // Kanan atas
      PhotoSlot(left: 1340, top: 115, width: 410, height: 410),
    ],
  ),
  // 11. The Days / Our Memoirs (1 Arch Atas + 6 Grid Bawah = 7 Slot)
  const FrameModel(
    id: 'frame_11',
    name: 'The Days Memoirs - Packed',
    imageAsset: 'assets/images/frames/11.png',
    tag: FrameTag.general,
    slotCount: 7,
    photoPositions: [
      PhotoSlot(
        left: 270,
        top: 76,
        width: 700,
        height: 700,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(270),
          topRight: Radius.circular(270),
          bottomLeft: Radius.zero,
          bottomRight: Radius.zero,
        ),
      ),
      PhotoSlot(left: 25, top: 965, width: 378, height: 410),
      PhotoSlot(left: 400, top: 965, width: 390, height: 410),
      PhotoSlot(left: 790, top: 965, width: 390, height: 410),
      PhotoSlot(left: 25, top: 1370, width: 380, height: 410),
      PhotoSlot(left: 400, top: 1370, width: 390, height: 410),
      PhotoSlot(left: 790, top: 1370, width: 390, height: 410),
    ],
  ),
  const FrameModel(
    id: 'frame_12',
    name: 'Merry Christmas Gingerbread Window',
    imageAsset: 'assets/images/frames/12.png',
    orientation: FrameOrientation.landscape,
    tag: FrameTag.christmas,
    slotCount: 5,
    photoPositions: [
      // 1. Kotak besar di sisi kiri
      PhotoSlot(left: 100, top: 420, width: 750, height: 510),
      // 2. Jendela atas kiri (lengkung di kiri atas)
      PhotoSlot(
        left: 1005,
        top: 320,
        width: 300,
        height: 350,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(140),
          topRight: Radius.circular(140),
          bottomLeft: Radius.zero,
          bottomRight: Radius.zero,
        ),
      ),
      PhotoSlot(
        left: 1300,
        top: 320,
        width: 300,
        height: 350,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(140),
          topRight: Radius.circular(140),
          bottomLeft: Radius.zero,
          bottomRight: Radius.zero,
        ),
      ),

      // 4. Jendela bawah kiri
      PhotoSlot(left: 1005, top: 675, width: 300, height: 350),
      // 5. Jendela bawah kanan
      PhotoSlot(left: 1300, top: 675, width: 300, height: 350),
    ],
  ),
  const FrameModel(
    id: 'frame_13',
    name: 'Merry Christmas From Santa',
    imageAsset: 'assets/images/frames/13.png',
    tag: FrameTag.christmas,
    orientation: FrameOrientation.landscape,
    slotCount: 3,
    photoPositions: [
      // 1. Kotak besar di kiri
      PhotoSlot(left: 50, top: 305, width: 800, height: 670),
      // 2. Kotak kanan atas
      PhotoSlot(left: 1155, top: 270, width: 475, height: 355),
      // 3. Kotak kanan bawah
      PhotoSlot(left: 1155, top: 630, width: 475, height: 355),
    ],
  ),
  const FrameModel(
    id: 'frame_14',
    name: 'Boarding Pass NYCC - Packed',
    tag: FrameTag.general,
    imageAsset: 'assets/images/frames/14.png',
    slotCount: 4,
    photoPositions: [
      // Kiri atas
      PhotoSlot(left: 70, top: 610, width: 530, height: 535),
      // Kanan atas
      PhotoSlot(left: 615, top: 610, width: 530, height: 535),
      // Kiri bawah
      PhotoSlot(left: 70, top: 1165, width: 530, height: 535),
      // Kanan bawah
      PhotoSlot(left: 615, top: 1165, width: 530, height: 535),
    ],
  ),
  const FrameModel(
    id: 'frame_15',
    name: 'Holly Holly Red Lace',
    tag: FrameTag.christmas,
    imageAsset: 'assets/images/frames/15.png',
    orientation: FrameOrientation.landscape,
    slotCount: 3,
    photoPositions: [
      // 1. Kotak besar di kiri
      PhotoSlot(left: 98, top: 345, width: 750, height: 580),
      // 2. Kotak kanan atas
      PhotoSlot(left: 1100, top: 210, width: 480, height: 380),
      // 3. Kotak kanan bawah
      PhotoSlot(left: 1100, top: 610, width: 480, height: 380),
    ],
  ),
  const FrameModel(
    id: 'frame_16',
    name: 'Feliz Navidad North Pole',
    tag: FrameTag.christmas,
    imageAsset: 'assets/images/frames/16.png',
    orientation: FrameOrientation.landscape,
    slotCount: 5,
    photoPositions: [
      // 1. Kotak besar di kiri
      PhotoSlot(left: 85, top: 260, width: 750, height: 655),
      // 2. Kanan atas kiri
      PhotoSlot(left: 925, top: 105, width: 420, height: 550),
      // 3. Kanan atas kanan
      PhotoSlot(left: 1360, top: 105, width: 420, height: 550),
      // 4. Kanan bawah kiri
      PhotoSlot(left: 925, top: 635, width: 420, height: 550),
      // 5. Kanan bawah kanan
      PhotoSlot(left: 1360, top: 635, width: 420, height: 550),
    ],
  ),
  const FrameModel(
    id: 'frame_17',
    name: "Season's Greetings Postcard",
    tag: FrameTag.christmas,
    imageAsset: 'assets/images/frames/17.png',
    slotCount: 7,
    photoPositions: [
      // 1. Kotak atas kiri
      PhotoSlot(left: 105, top: 290, width: 555, height: 375),
      // 2-4. Baris 1 bawah (3 slot)
      PhotoSlot(left: 10, top: 885, width: 390, height: 410),
      PhotoSlot(left: 410, top: 885, width: 390, height: 410),
      PhotoSlot(left: 810, top: 885, width: 390, height: 410),
      // 5-7. Baris 2 bawah (3 slot)
      PhotoSlot(left: 10, top: 1290, width: 390, height: 410),
      PhotoSlot(left: 410, top: 1290, width: 390, height: 410),
      PhotoSlot(left: 810, top: 1290, width: 390, height: 410),
    ],
  ),
  const FrameModel(
    id: 'frame_18',
    name: "Star Border Our Memoir's",
    tag: FrameTag.general,
    imageAsset: 'assets/images/frames/18.png',
    slotCount: 6,
    photoPositions: [
      // Baris 1
      PhotoSlot(left: 70, top: 80, width: 520, height: 470),
      PhotoSlot(left: 605, top: 80, width: 520, height: 470),
      // Baris 2
      PhotoSlot(left: 70, top: 555, width: 520, height: 470),
      PhotoSlot(left: 605, top: 555, width: 520, height: 470),
      // Baris 3
      PhotoSlot(left: 70, top: 1045, width: 520, height: 470),
      PhotoSlot(left: 605, top: 1045, width: 520, height: 470),
    ],
  ),
  const FrameModel(
    id: 'frame_19',
    name: "Dark Grid Our Memoir's",
    tag: FrameTag.general,
    imageAsset: 'assets/images/frames/19.png',
    slotCount: 6,
    photoPositions: [
      // Baris 1
      PhotoSlot(left: 20, top: 20, width: 575, height: 510),
      PhotoSlot(left: 605, top: 20, width: 575, height: 510),
      // Baris 2
      PhotoSlot(left: 20, top: 550, width: 575, height: 510),
      PhotoSlot(left: 605, top: 550, width: 575, height: 510),
      // Baris 3
      PhotoSlot(left: 20, top: 1050, width: 575, height: 510),
      PhotoSlot(left: 605, top: 1050, width: 575, height: 510),
    ],
  ),
];

int framePriority(FrameModel frame, FrameTag? eventTag) {
  if (eventTag != null && frame.tag == eventTag) return 1;
  if (frame.orientation == FrameOrientation.landscape) return 2;
  if (frame.name.toLowerCase().contains('packed')) return 3;
  return 4;
}

List<FrameModel> sortedFrames(FrameTag? eventTag) {
  final sorted = List<FrameModel>.from(dataFrames);
  sorted.sort((a, b) {
    final pA = framePriority(a, eventTag);
    final pB = framePriority(b, eventTag);
    if (pA != pB) return pA.compareTo(pB);
    return a.id.compareTo(b.id);
  });
  return sorted;
}
