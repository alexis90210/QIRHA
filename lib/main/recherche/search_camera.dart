// ignore_for_file: non_constant_identifier_names

import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:glass/glass.dart';
import 'package:heroicons/heroicons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/miss_permissions.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/camera_gallery_preview.dart';
import 'package:qirha/widgets/image_scanner_simulator.dart';

List<CameraDescription> cameras = [];

class SearchWithCamera extends StatefulWidget {
  const SearchWithCamera({super.key});

  @override
  State<SearchWithCamera> createState() => _SearchWithCameraState();
}

class _SearchWithCameraState extends State<SearchWithCamera>
    with WidgetsBindingObserver {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  bool isFront = false;
  bool isFlashActived = false;
  bool isAuth = true;
  List<AssetEntity> _imagesGallery = [];
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _currentAlbum;

  @override
  void initState() {
    super.initState();
    fetchAlbums();
    _initializeCamera();
    WidgetsBinding.instance.addObserver(this);
    isFront = false;
  }

  @override
  void dispose() {
    _controller.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              return const MissingPermissionScreen();
            }

            return Stack(
              children: [
                Stack(
                  children: [cameraFullScreen(), cameraControlsArea(context)],
                ),
                buttonToTakePhoto(context),
              ],
            );
          } else {
            return SizedBox(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
            ).asGlass(tintColor: Colors.black);
          }
        },
      ),
    );
  }

  Positioned buttonToTakePhoto(BuildContext context) {
    return Positioned(
      bottom: 130,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Center(
          child: GestureDetector(
            onTap: _takePicture,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: Colors.white.withOpacity(.35),
              ),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: PRIMARY,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Column cameraControlsArea(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        cameraTopControls(context),
        cameraBottomControls(context).asGlass(
          tintColor: isAuth ? Colors.black : DANGER,
          blurX: 60,
          blurY: 60,
        ),
      ],
    );
  }

  SizedBox cameraBottomControls(BuildContext context) {
    return SizedBox(
      height: 110,
      width: MediaQuery.of(context).size.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: isAuth
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        customText(
                          'Photos (${_imagesGallery.length})',
                          style: TextStyle(
                            fontSize: 14,
                            color: WHITE,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => customModalResizable(
                            context,
                            home: ImagePickerScreen(
                              onImageSelected: (AssetEntity selectedImage) =>
                                  CustomPageRoute(
                                    ImageScannerSimulator(
                                      selectedImage: selectedImage,
                                    ),
                                    context,
                                  ),
                            ),
                            heightPercent: .9,
                          ),
                          child: Row(
                            children: [
                              espacementWidget(width: 3),
                              customText(
                                "Gallerie",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: WHITE,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              espacementWidget(width: 3),
                              HeroIcon(
                                HeroIcons.chevronRight,
                                color: WHITE,
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: customText(
                        "Acces photos & Videos refuse",
                        style: TextStyle(
                          fontSize: 14,
                          color: isAuth ? WHITE : DANGER,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ),
          ).asGlass(tintColor: PRIMARY),
          espacementWidget(height: 10),
          isAuth
              ? photoManagerAlbumList(context)
              : Center(
                  child: GestureDetector(
                    onTap: () async => await PhotoManager.openSetting(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: DANGER,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: customText(
                        'Autoriser ?',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: WHITE,
                        ),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  SingleChildScrollView photoManagerAlbumList(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const SizedBox(width: 10, height: 10),
          for (var index = 0; index < _imagesGallery.length; index++)
            GestureDetector(
              onTap: () => CustomPageRoute(
                ImageScannerSimulator(selectedImage: _imagesGallery[index]),
                context,
              ),
              child: SizedBox(
                width: 57,
                height: 57,
                child: Container(
                  margin: const EdgeInsets.all(2),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image(
                      image: AssetEntityImageProvider(_imagesGallery[index]),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text('Failed to load image'),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Positioned cameraTopControls(BuildContext context) {
    return Positioned(
      right: 0,
      top: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            espacementWidget(height: 150),
            controlsIconItem(
              context,
              icon: HeroIcons.chevronLeft,
              onTap: () => Navigator.of(context).pop(),
            ),
            espacementWidget(height: 30),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(width: 1, color: GREY),
              ),
              child: customText(
                'MAX',
                style: TextStyle(fontSize: 8, color: GREY),
              ),
            ),
            espacementWidget(height: 30),
            controlsIconItem(
              context,
              icon: isFlashActived ? HeroIcons.bolt : HeroIcons.boltSlash,
              onTap: () => {
                setState(() {
                  isFlashActived = !isFlashActived;
                }),
                onSetFlashModeButtonPressed(),
              },
            ),
            espacementWidget(height: 30),
            controlsIconItem(
              context,
              icon: HeroIcons.arrowPathRoundedSquare,
              onTap: _changeCamera,
            ),
          ],
        ),
      ),
    );
  }

  GestureDetector controlsIconItem(
    BuildContext context, {
    required HeroIcons icon,
    Function()? onTap,
    bool isRotate = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: HeroIcon(icon, color: GREY, size: 20),
      ),
    );
  }

  Widget cameraFullScreen() {
    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * _controller.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;
    return Align(
      alignment: Alignment.center,
      child: Transform.scale(
        scale: scale,
        child: GestureDetector(
          onDoubleTap: refreshCamera,
          child: CameraPreview(_controller),
        ),
      ),
    );
  }

  void _initializeCamera() async {
    _controller = CameraController(cameras[0], ResolutionPreset.max);
    _initializeControllerFuture = _controller.initialize();
  }

  _takePicture() async {
    var image = await _controller.takePicture();
    final String path = image.path;
    final File file = File(path);

    final String directoryName = 'qirha';
    final Directory directory = Directory(
      '${(await getApplicationDocumentsDirectory()).path}/$directoryName',
    );

    if (!directory.existsSync()) {
      directory.createSync();
    }

    final String imagePath = '${directory.path}/${_idGenerator()}.jpg';
    file.copy(imagePath);

    final AssetEntity assetEntity = await PhotoManager.editor.saveImageWithPath(
      file.path,
      title: 'qirha',
    );

    // ignore: use_build_context_synchronously
    return CustomPageRoute(
      ImageScannerSimulator(selectedImage: assetEntity),
      context,
    );
  }

  String _idGenerator() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  Future<void> _changeCamera() async {
    if (cameras.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Camera frontale non disponible')),
      );
      return;
    }

    setState(() {
      isFront = !isFront;
    });

    try {
      await _controller.setDescription(isFront ? cameras[1] : cameras[0]);
    } on CameraException {
      rethrow;
    }
  }

  Future<void> setFlashMode(FlashMode mode) async {
    try {
      await _controller.setFlashMode(mode);
    } on CameraException {
      rethrow;
    }
  }

  void onSetFlashModeButtonPressed() {
    FlashMode mode = isFlashActived ? FlashMode.torch : FlashMode.off;
    setFlashMode(mode).then((_) {
      if (mounted) {
        setState(() {});
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Flash mode set to ${mode.toString().split('.').last}'),
        ),
      );
    });
  }

  refreshCamera() {
    setState(() {
      _initializeControllerFuture = _controller.initialize();
    });
  }

  Future<void> fetchAlbums() async {
    _albums = await PhotoManager.getAssetPathList();
    if (_albums.isNotEmpty) {
      setState(() {
        _currentAlbum = _albums[0];
        fetchImages(_currentAlbum!);
      });
    } else {
      setState(() {
        isAuth = false;
      });
    }
  }

  Future<void> fetchImages(AssetPathEntity album) async {
    _currentAlbum = album;
    List<AssetEntity> images = await album.getAssetListRange(
      start: 0,
      end: 100,
    );
    setState(() {
      _imagesGallery = images;
      isAuth = _imagesGallery.isNotEmpty;
    });
  }
}
