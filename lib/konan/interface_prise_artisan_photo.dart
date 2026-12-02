import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:camera/camera.dart';
import 'package:cnmci/konan/beans/stats_bean_manager.dart';
import 'package:cnmci/konan/model/derniere_operation.dart';
import 'package:cnmci/konan/model/enrolement_paiement.dart';
import 'package:cnmci/konan/model/parametre.dart';
import 'package:cnmci/konan/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart';

import '../main.dart';
import 'beans/message_response.dart';
import 'model/artisan.dart';
import 'objets/constants.dart';

class InterfacePriseArtisanPhoto extends StatefulWidget {
  const InterfacePriseArtisanPhoto({Key? key}) : super(key: key);

  @override
  State<InterfacePriseArtisanPhoto> createState() => _InterfacePriseArtisanPhoto();
}

class _InterfacePriseArtisanPhoto extends State<InterfacePriseArtisanPhoto> with WidgetsBindingObserver {

  // Attributes :
  double spacingSteps = 40;
  int stepForPhoto = 0;
  int artisanId = 0;
  bool cameraOnPause = false;

  late BuildContext dialogContext;
  bool flagSendData = false;
  bool flagServerResponse = false;
  bool closeAlertDialog = false;
  bool switchUploadFile = false;

  CameraController? _cameraController;
  late Future<void> _initializeControllerFuture;
  late CameraDescription laCamera;

  XFile? photoArtisan;
  XFile? photoDiplome;
  XFile? photoRecto;
  XFile? photoVerso;
  XFile? photoAutre;
  //
  bool uploadPhotoArtisan = false;
  bool uploadPhotoDiplome = false;
  bool uploadPhotoRecto = false;
  bool uploadPhotoVerso = false;
  bool uploadPhotoAutre = false;

  io.File? fileUploadPhotoArtisan;
  io.File? fileUploadPhotoDiplome;
  io.File? fileUploadPhotoRecto;
  io.File? fileUploadPhotoVerso;
  io.File? fileUploadPhotoAutre;

  // Gps Permission
  bool gpsPermission = true;
  double latitude = 0.0;
  double longitude = 0.0;
  double precisionGps = 0.0;
  bool streamGps = false;
  late StreamSubscription<Position> positionStream;

  TextEditingController photoArtisanController = TextEditingController();
  TextEditingController photoDiplomeController = TextEditingController();
  TextEditingController photoRectoController = TextEditingController();
  TextEditingController photoVersoController = TextEditingController();
  TextEditingController photoAutreController = TextEditingController();

  double _currentDiscreteSliderValue = gpsPrecisionAccuracyMin;
  int offlineMode = 0;
  static const double idCardAspectRatio = 85.6 / 53.98;


  // METHODS :
  @override
  void initState() {
    super.initState();

    // init :
    pickOfflineStatus();
    photoArtisanController.text = "";
    photoDiplomeController.text = "";
    photoRectoController.text = "";
    photoVersoController.text = "";
    setUpCameraController();
  }

  void pickOfflineStatus() async{
    Parametre? param = await outil.findParameter();
    offlineMode = param != null ? param.param1 : 0;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Pause GPS if APPLICATION loses focus
    if(state == AppLifecycleState.inactive && streamGps){
      positionStream.pause();
    }
    else if(state == AppLifecycleState.resumed && streamGps){
      positionStream.resume();
    }

    if(_cameraController?.value.isInitialized == false){
      return;
    }

    if(state == AppLifecycleState.inactive){
      _cameraController?.dispose();
    }
    else if(state == AppLifecycleState.resumed){
      // set up :
      setUpCameraController();
    }
  }

  Future<void> setUpCameraController() async{
    final cameras = await availableCameras();
    laCamera = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.back);

    _cameraController = CameraController(
      // Get a specific camera from the list of available cameras.
      laCamera,
      // Define the resolution to use.
      ResolutionPreset.high,
    );
    // Next, initialize the controller. This returns a Future.
    //_initializeControllerFuture = _cameraController!.initialize();
    _cameraController?.initialize().then((_){
      if(!mounted){
        return;
      }
      setState(() {

      });
    }).catchError(
        (Object e){
          print(e);
        }
    );
  }

  void releaseCamera(){
    if(_cameraController != null && _cameraController?.value.isInitialized == true){
      _cameraController!.dispose();
    }
  }

  Rect _calculateOverlayRect(Size screenSize) {
    final double cardWidth = screenSize.width * 0.88; // 88% de la largeur de l'écran
    final double cardHeight = cardWidth / idCardAspectRatio;
    final double left = (screenSize.width - cardWidth) / 2;
    final double top = (screenSize.height - cardHeight) / 2;
    return Rect.fromLTWH(left, top, cardWidth, cardHeight);
  }

  @override
  void dispose() {
    super.dispose();

    // In case BACK BUTTON is pressed :
    if(streamGps){
      streamGps = false;
      positionStream.cancel();
    }

    // Dispose of the controller when the widget is disposed.
    releaseCamera();
    //_artisanControllerX.dispose();
  }

  Widget lesEtapes(){
    return Container(
      margin: const EdgeInsets.only(top: 17, left: 10, right: 10, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(left: spacingSteps, right: spacingSteps),
            child: Text('1',
              style: TextStyle(
                fontSize: 30,
                color: Colors.black,
                fontWeight: FontWeight.normal,
              ),),
          ),
          Container(
              margin: EdgeInsets.only(left: spacingSteps, right: spacingSteps),
              child: Text('2',
                style: TextStyle(
                  fontSize: 30,
                  color: Colors.black,
                  fontWeight: FontWeight.normal,
                ),)
          ),
          Container(
              margin: EdgeInsets.only(left: spacingSteps, right: spacingSteps),
              child: Text('3',
                style: TextStyle(
                  fontSize: 30,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),)
          ),
        ],
      ),
    );
  }

  List<Widget> photoDocuments(){
    return [
      lesEtapes(),
      Visibility(
          visible: stepForPhoto > 7,
          child: Container(
            padding: const EdgeInsets.only(left: 10, right: 10, top: 30),
            height: MediaQuery.sizeOf(context).height * 0.50,
            width: MediaQuery.sizeOf(context).width * 0.80,
            child: CameraPreview(_cameraController!),
          )
      ),

      Visibility(
          visible: stepForPhoto == 7,
          child: Container(
              margin: EdgeInsets.only(top: 15, right: 10, left: 10, bottom: 15),
              child: ElevatedButton.icon(
                style: ButtonStyle(
                    backgroundColor: WidgetStateColor.resolveWith((states) => boutonAnnuler)
                ),
                label: const Text("Annuler",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold
                    )
                ),
                onPressed: () async {
                  try {
                    await _cameraController!.pausePreview();
                    cameraOnPause = true;
                    // Reset :
                    setState(() {
                      stepForPhoto = 0;
                    });
                    /*
                    await _cameraController!.pausePreview();
                    setState(() {
                      stepForPhoto = 0;
                    });*/
                  } catch (e) {
                    // Nothing
                  }
                },
                icon: const Icon(
                  Icons.cancel,
                  size: 20,
                  color: Colors.white,
                ),
              )
          )
      ),

      Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(left: 10, right: 10, top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Photo Artisan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18
              ),
            ),
            Divider(
              height: 3,
              thickness: 2,
              color: Colors.brown,
            )
          ],
        ),
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: (MediaQuery.of(context).size.width / 2) - 20,
                child: ElevatedButton.icon(
                  style: ButtonStyle(
                      backgroundColor: WidgetStateColor.resolveWith((states) => Colors.brown)
                  ),
                  label: const Text("Appareil photo",
                      style: TextStyle(
                          color: Colors.white
                      )
                  ),
                  onPressed: () async {
                    try {
                      // Ensure that the camera is initialized.
                      if (stepForPhoto == 0) {
                        //setState(() {
                          if (cameraOnPause) {
                            cameraOnPause = false;
                            _cameraController!.resumePreview();
                          }
                          stepForPhoto++;
                        //});
                          displayCameraDialog(1);
                      }
                      else {
                        final image = await _cameraController!.takePicture();
                        photoArtisan = image;
                        photoArtisanController.text = photoArtisan!.name;
                        await _cameraController!.pausePreview();
                        cameraOnPause = true;
                        uploadPhotoArtisan = false;
                        // Reset :
                        setState(() {
                          stepForPhoto = 0;
                        });
                      }
                    } catch (e) {
                      // If an error occurs, log the error to the console.
                    }
                  },
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                  width: (MediaQuery.of(context).size.width / 2) - 20,
                  child: ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith((states) => photoIdentite)
                    ),
                    label: const Text("Uploader",
                        style: TextStyle(
                            color: Colors.white
                        )
                    ),
                    onPressed: () async {
                      try {
                        // Try to pick files :
                        PlatformFile? result = await FilePicker.pickFile();
                        if (result != null) {
                          fileUploadPhotoArtisan = io.File(result.path!);
                          photoArtisanController.text = result.name;
                          setState(() {
                            uploadPhotoArtisan = true;
                          });
                        }
                      } catch (e) {
                        // If an error occurs, log the error to the console.
                      }
                    },
                    icon: const Icon(
                      Icons.upload_file,
                      size: 20,
                      color: Colors.white,
                    ),
                  )
              ),
            ],
          )
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextField(
                enabled: false,
                controller: photoArtisanController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Photo Artisan...',
                ),
                style: TextStyle(
                    height: 0.8
                ),
                textAlignVertical: TextAlignVertical.bottom,
                textAlign: TextAlign.right,
              )
          )
      ),

      Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(left: 10, right: 10, top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Diplôme',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18
              ),
            ),
            Divider(
              height: 3,
              thickness: 2,
              color: Colors.brown,
            )
          ],
        ),
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: (MediaQuery.of(context).size.width / 2) - 20,
                child: ElevatedButton.icon(
                  style: ButtonStyle(
                      backgroundColor: WidgetStateColor.resolveWith((states) => Colors.grey)
                  ),
                  label: const Text("Appareil photo",
                      style: TextStyle(
                          color: Colors.white
                      )
                  ),
                  onPressed: () async {
                    try {
                      // Ensure that the camera is initialized.
                      if (stepForPhoto == 0) {
                        //setState(() {
                        if (cameraOnPause) {
                          cameraOnPause = false;
                          _cameraController!.resumePreview();
                        }
                        stepForPhoto++;
                        //});
                        displayCameraDialog(2);
                      }
                    } catch (e) {
                      // If an error occurs, log the error to the console.
                    }
                  },
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                  width: (MediaQuery.of(context).size.width / 2) - 20,
                  child: ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith((states) => photoIdentite)
                    ),
                    label: const Text("Uploader",
                        style: TextStyle(
                            color: Colors.white
                        )
                    ),
                    onPressed: () async {
                      try {
                        // Try to pick files :
                        PlatformFile? result = await FilePicker.pickFile();
                        if (result != null) {
                          fileUploadPhotoDiplome = io.File(result.path!);
                          photoDiplomeController.text = result.name;
                          setState(() {
                            uploadPhotoDiplome = true;
                          });
                        }
                      } catch (e) {
                        // If an error occurs, log the error to the console.
                      }
                    },
                    icon: const Icon(
                      Icons.upload_file,
                      size: 20,
                      color: Colors.white,
                    ),
                  )
              ),
            ],
          )
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextField(
                enabled: false,
                controller: photoDiplomeController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Photo Diplôme...',
                ),
                style: TextStyle(
                    height: 0.8
                ),
                textAlignVertical: TextAlignVertical.bottom,
                textAlign: TextAlign.right,
              )
          )
      ),

      Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(left: 10, right: 10, top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pièce Recto',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18
              ),
            ),
            Divider(
              height: 3,
              thickness: 2,
              color: Colors.brown,
            )
          ],
        ),
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: (MediaQuery.of(context).size.width / 2) - 20,
                child: ElevatedButton.icon(
                  style: ButtonStyle(
                      backgroundColor: WidgetStateColor.resolveWith((states) => Colors.deepOrangeAccent)
                  ),
                  label: const Text("Appareil photo",
                      style: TextStyle(
                          color: Colors.white
                      )
                  ),
                  onPressed: () async {
                    try {
                      // Ensure that the camera is initialized.
                      if (stepForPhoto == 0) {
                        //setState(() {
                        if (cameraOnPause) {
                          cameraOnPause = false;
                          _cameraController!.resumePreview();
                        }
                        stepForPhoto++;
                        //});
                        displayCameraDialog(3);
                      }
                    } catch (e) {
                      // If an error occurs, log the error to the console.
                    }
                  },
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                  width: (MediaQuery.of(context).size.width / 2) - 20,
                  child: ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith((states) => photoIdentite)
                    ),
                    label: const Text("Uploader",
                        style: TextStyle(
                            color: Colors.white
                        )
                    ),
                    onPressed: () async {
                      try {
                        // Try to pick files :
                        PlatformFile? result = await FilePicker.pickFile();
                        if (result != null) {
                          fileUploadPhotoRecto = io.File(result.path!);
                          photoRectoController.text = result.name;
                          setState(() {
                            uploadPhotoRecto = true;
                          });
                        }
                      } catch (e) {
                        // If an error occurs, log the error to the console.
                      }
                    },
                    icon: const Icon(
                      Icons.upload_file,
                      size: 20,
                      color: Colors.white,
                    ),
                  )
              ),
            ],
          )
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextField(
                enabled: false,
                controller: photoRectoController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Fichier Recto...',
                ),
                style: TextStyle(
                    height: 0.8
                ),
                textAlignVertical: TextAlignVertical.bottom,
                textAlign: TextAlign.right,
              )
          )
      ),

      Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(left: 10, right: 10, top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pièce Verso',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18
              ),
            ),
            Divider(
              height: 3,
              thickness: 2,
              color: Colors.brown,
            )
          ],
        ),
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: (MediaQuery.of(context).size.width / 2) - 20,
                child: ElevatedButton.icon(
                  style: ButtonStyle(
                      backgroundColor: WidgetStateColor.resolveWith((states) => Colors.blue)
                  ),
                  label: const Text("Appareil photo",
                      style: TextStyle(
                          color: Colors.white
                      )
                  ),
                  onPressed: () async {
                    try {
                      // Ensure that the camera is initialized.
                      if (stepForPhoto == 0) {
                        //setState(() {
                        if (cameraOnPause) {
                          cameraOnPause = false;
                          _cameraController!.resumePreview();
                        }
                        stepForPhoto++;
                        //});
                        displayCameraDialog(4);
                      }
                    } catch (e) {
                      // If an error occurs, log the error to the console.
                    }
                  },
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                  width: (MediaQuery.of(context).size.width / 2) - 20,
                  child: ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith((states) => photoIdentite)
                    ),
                    label: const Text("Uploader",
                        style: TextStyle(
                            color: Colors.white
                        )
                    ),
                    onPressed: () async {
                      try {
                        // Try to pick files :
                        PlatformFile? result = await FilePicker.pickFile();
                        if (result != null) {
                          fileUploadPhotoVerso = io.File(result.path!);
                          photoVersoController.text = result.name;
                          setState(() {
                            uploadPhotoVerso = true;
                          });
                        }
                      } catch (e) {
                        // If an error occurs, log the error to the console.
                      }
                    },
                    icon: const Icon(
                      Icons.upload_file,
                      size: 20,
                      color: Colors.white,
                    ),
                  )
              ),
            ],
          )
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextField(
                enabled: false,
                controller: photoVersoController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Fichier Verso...',
                ),
                style: TextStyle(
                    height: 0.8
                ),
                textAlignVertical: TextAlignVertical.bottom,
                textAlign: TextAlign.right,
              )
          )
      ),

      Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(left: 10, right: 10, top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Autre document',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18
              ),
            ),
            Divider(
              height: 3,
              thickness: 2,
              color: Colors.brown,
            )
          ],
        ),
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: (MediaQuery.of(context).size.width / 2) - 20,
                child: ElevatedButton.icon(
                  style: ButtonStyle(
                      backgroundColor: WidgetStateColor.resolveWith((states) => Colors.green)
                  ),
                  label: const Text("Appareil photo",
                      style: TextStyle(
                          color: Colors.white
                      )
                  ),
                  onPressed: () async {
                    try {
                      // Ensure that the camera is initialized.
                      if (stepForPhoto == 0) {
                        //setState(() {
                        if (cameraOnPause) {
                          cameraOnPause = false;
                          _cameraController!.resumePreview();
                        }
                        stepForPhoto++;
                        //});
                        displayCameraDialog(5);
                      }
                    } catch (e) {
                      // If an error occurs, log the error to the console.
                    }
                  },
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                  width: (MediaQuery.of(context).size.width / 2) - 20,
                  child: ElevatedButton.icon(
                    style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith((states) => photoIdentite)
                    ),
                    label: const Text("Uploader",
                        style: TextStyle(
                            color: Colors.white
                        )
                    ),
                    onPressed: () async {
                      try {
                        // Try to pick files :
                        PlatformFile? result = await FilePicker.pickFile();
                        if (result != null) {
                          fileUploadPhotoAutre = io.File(result.path!);
                          photoAutreController.text = result.name;
                          setState(() {
                            uploadPhotoAutre = true;
                          });
                        }
                      } catch (e) {
                        // If an error occurs, log the error to the console.
                      }
                    },
                    icon: const Icon(
                      Icons.upload_file,
                      size: 20,
                      color: Colors.white,
                    ),
                  )
              ),
            ],
          )
      ),
      Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextField(
                enabled: false,
                controller: photoAutreController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Fichier Autre...',
                ),
                style: TextStyle(
                    height: 0.8
                ),
                textAlignVertical: TextAlignVertical.bottom,
                textAlign: TextAlign.right,
              )
          )
      ),

      SizedBox(
        height: 40,
      ),
      Visibility(
        visible: streamGps,
          child: Container(
            margin: EdgeInsets.only(left: 10, right: 10, top: 20),
            child: Text('Précision actuelle : $precisionGps m'),
          )
      ),
      Visibility(
          visible: streamGps,
          child: Slider(
            activeColor: Colors.brown,
              value: _currentDiscreteSliderValue,
              min: gpsPrecisionAccuracyMin,
              divisions: gpsPrecisionAccuracyDivision,
              max: gpsPrecisionAccuracyMax,
              onChanged: (double valeur){
                setState(() {
                  _currentDiscreteSliderValue = valeur;
                });
              }
          )
      ),
      Visibility(
          visible: streamGps,
          child: Container(
            margin: EdgeInsets.only(left: 10, right: 10, top: 20),
            child: Text('Précision minimale : $_currentDiscreteSliderValue m',
            style: TextStyle(
              fontWeight: FontWeight.bold
            ),
            ),
          )
      ),
      Container(
        margin: EdgeInsets.only(top: defaultTargetPlatform == TargetPlatform.iOS ? 50 : 30, left: 10, right: 10, bottom: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton.icon(
              style: ButtonStyle(
                  backgroundColor: WidgetStateColor.resolveWith((states) => Colors.blueGrey)
              ),
              label: const Text("Retour",
                  style: TextStyle(
                      color: Colors.white
                  )),
              onPressed: () {

                if(stepForPhoto > 0){
                  // Close CAMERA
                  _cameraController?.pausePreview();
                  _cameraController?.dispose();
                }
                if(streamGps){
                  positionStream.pause();
                  positionStream.cancel();
                }
                // Leave :
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Colors.white,
              ),
            ),
            Visibility(
              visible: ((photoArtisan != null || fileUploadPhotoArtisan != null) && gpsPermission) ||
                artisanToManage.id != 0,
                child: ElevatedButton.icon(
                  style: ButtonStyle(
                      iconAlignment: IconAlignment.end,
                      backgroundColor: WidgetStateColor.resolveWith((states) => Colors.brown)
                  ),
                  label: Text("Enregistrer",
                      style: TextStyle(
                          color: Colors.white
                      )
                  ),
                  onPressed: () async {
                    if(artisanToManage.id == 0) {
                      if (!streamGps) {
                        // check on ville :
                        if (photoArtisanController.text.isEmpty) {
                          displayToast(
                              'Veuillez prendre obligatoirement une PHOTO de l\'artisan !');
                          return;
                        }

                        // Get GPS POSITION :
                        try {
                          var getstreamGpsData = await MesServices()
                              .determinePositionStream();

                          if (getstreamGpsData) {
                            setState(() {
                              streamGps = getstreamGpsData;
                            });

                            final LocationSettings locationSettings = LocationSettings(
                              accuracy: LocationAccuracy.high,
                            );

                            positionStream =
                                Geolocator.getPositionStream(
                                    locationSettings: locationSettings).listen(
                                        (Position? position) {
                                      if (position != null) {
                                        setState(() {
                                          latitude = position.latitude;
                                          longitude = position.longitude;
                                          precisionGps = double.parse(
                                              position.accuracy.toStringAsFixed(
                                                  2));
                                          if (precisionGps <
                                              gpsPrecisionAccuracy ||
                                              precisionGps <
                                                  _currentDiscreteSliderValue) {
                                            // Reset this :
                                            positionStream.cancel();
                                            // Send DATA :
                                            displayDataSending();
                                          }
                                        });
                                      }
                                    }
                                );
                          }
                          else {
                            displayToast('Veuillez autoriser le GPS !');
                          }
                        } catch (e) {
                          displayToast('Le GPS est obligatoire !');
                          setState(() {
                            gpsPermission = false;
                          });
                        }
                      }
                    }
                    else{
                      //
                      displayDataSending();
                    }
                  },
                  icon: Icon(
                    Icons.send,
                    size: 20,
                    color: Colors.white,
                  ),
                )
            )
          ],
        ),
      )
    ];
  }

  void displayCameraDialog(int step){
    showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          dialogContext = context;
          return PopScope(
              canPop: false,
              child: AlertDialog(
                  title: Text('Prendre photo'),
                  content: Container(
                    padding: const EdgeInsets.only(left: 5, right: 5, top: 5),
                    height: MediaQuery.sizeOf(context).height * 0.50,
                    child: Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5, bottom: 15),
                          height: MediaQuery.sizeOf(context).height * 0.40,
                          width: MediaQuery.sizeOf(context).width * 0.90,
                          child: CameraPreview(_cameraController!),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton.icon(
                              style: ButtonStyle(
                                  backgroundColor: WidgetStateColor.resolveWith((states) => Colors.redAccent)
                              ),
                              label: const Text("Annuler",
                                  style: TextStyle(
                                      color: Colors.white
                                  )
                              ),
                              onPressed: () async {
                                cancelCameraDialog();
                              },
                              icon: const Icon(
                                Icons.upload_file,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                            ElevatedButton.icon(
                              style: ButtonStyle(
                                  backgroundColor: WidgetStateColor.resolveWith((states) => photoIdentite)
                              ),
                              label: const Text("Capturer",
                                  style: TextStyle(
                                      color: Colors.white
                                  )
                              ),
                              onPressed: () async {
                                try {
                                  final image = await _cameraController!.takePicture();
                                  switch(step){
                                    case 1:
                                      photoArtisan = image;
                                      photoArtisanController.text = image.name;
                                      uploadPhotoArtisan = false;
                                      break;

                                    case 2:
                                      photoDiplome = image;
                                      photoDiplomeController.text = image.name;
                                      uploadPhotoDiplome = false;
                                      break;

                                    case 3:
                                      photoRecto = image;
                                      photoRectoController.text = image.name;
                                      uploadPhotoRecto = false;
                                      break;

                                    case 4:
                                      photoVerso = image;
                                      photoVersoController.text = image.name;
                                      uploadPhotoVerso = false;
                                      break;

                                    default:
                                      // AUTRE DOCUMENT
                                      photoAutre = image;
                                      photoAutreController.text = image.name;
                                      uploadPhotoAutre = false;
                                      break;
                                  }
                                  await _cameraController!.pausePreview();
                                  cameraOnPause = true;
                                  // Reset :
                                  closeCameraDialog();
                                } catch (e) {
                                  // If an error occurs, log the error to the console.
                                }
                              },
                              icon: const Icon(
                                Icons.upload_file,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  )
              )
          );
        }
        );
  }

  void cancelCameraDialog() async{
    Navigator.pop(dialogContext);
    await _cameraController!.pausePreview();
    cameraOnPause = true;
    // Reset :
    setState(() {
      stepForPhoto = 0;
    });
  }

  void closeCameraDialog(){
    Navigator.pop(dialogContext);
    setState(() {
      stepForPhoto = 0;
    });
  }

  void displayDataSending(){
    showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          dialogContext = context;
          return PopScope(
              canPop: false,
              child: AlertDialog(
                  title: Text('Information'),
                  content: SizedBox(
                      height: 100,
                      child: Column(
                        children: [
                          Text('Veuillez patienter ...'),
                          const SizedBox(
                            height: 20,
                          ),
                          const SizedBox(
                              height: 30.0,
                              width: 30.0,
                              child:
                              CircularProgressIndicator(
                                valueColor:
                                AlwaysStoppedAnimation<
                                    Color>(Colors.blue),
                                strokeWidth: 3.0,
                              ))
                        ],
                      )
                  )
              )
          );
        });

    flagSendData = true;
    flagServerResponse = true;

    sendArtisanData();

    Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!flagServerResponse) {
          Navigator.pop(dialogContext);
          timer.cancel();

          if (!flagSendData) {
            Navigator.pop(context, 1);
          }
        }
      },
    );
  }

  void displayToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0);
  }

  void displayToastShort(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0);
  }

  String convertPhotoToString(XFile data){
    final bytes = io.File(data.path).readAsBytesSync();
    String img64 = base64Encode(bytes);
    return img64;
  }

  String convertUploadedFile(io.File file){
    final bytes = file.readAsBytesSync();
    String img64 = base64Encode(bytes);
    return img64;
  }

  // Check if PHOTO ARTISAN has been taken :
  String checkPhotoArtisan(){
    if(photoArtisanController.text.isNotEmpty) {
      if (uploadPhotoArtisan) {
        return convertUploadedFile(fileUploadPhotoArtisan!);
      }
      else if (photoArtisan != null) {
        return convertPhotoToString(photoArtisan!);
      }
      else {
        // This BLOCK is not necessary :
        return "";
      }
    }
    else{
      return artisanToManage.photo_artisan;
    }
  }

  String factoriseDocumentProcessing(TextEditingController editingController, bool uploadPhoto, io.File? fileUpload, XFile? photoEntite, int choice){
    if(editingController.text.isNotEmpty) {
      if (uploadPhoto) {
        return convertUploadedFile(fileUpload!);
      }
      else if (photoEntite != null) {
        return convertPhotoToString(photoEntite);
      }
      else {
        // This BLOCK is not necessary :
        return "";
      }
    }
    else{
      if(choice == 1){
        return artisanToManage.photo_artisan;
      }
      else if(choice == 2){
        return artisanToManage.photo_diplome;
      }
      else if(choice == 3){
        return artisanToManage.photo_cni_recto;
      }
      else if(choice == 4){
        return artisanToManage.photo_cni_verso;
      }
      else{
        return artisanToManage.photoAutre;
      }
    }
  }

  String checkOtherPhotoType(XFile? picture, String photo, String libPhoto){
    if(libPhoto.isNotEmpty) {
      return convertPhotoToString(picture!);
    }
    else{
      return photo;
    }
  }

  Future<void> sendArtisanData() async {
    // First Call this :
    if(offlineMode == 0){
      // Online : SEND DATA :
      var localToken = await MesServices().checkJwtExpiration();
      final url = Uri.parse('${dotenv.env['URL_BACKEND']}manage-artisanmobile');
      try {
        var response = await post(url,
            headers: {
              "Content-Type": "application/json",
              'Authorization': 'Bearer $localToken'
            },
            body: jsonEncode({
              "id" : artisanToManage.id,
              "civilite" : artisanToManage.civilite,
              "nom" : artisanToManage.nom,
              "prenom" : artisanToManage.prenom,
              "date_naissance" : artisanToManage.date_naissance,
              "lieu_naissance" : artisanToManage.lieu_naissance.toString(),
              "lieu_naissance_autre" : artisanToManage.lieu_naissance_autre,
              "nationalite" : artisanToManage.nationalite.toString(),
              "cnps" : artisanToManage.cnps,
              "cmu" : artisanToManage.cmu,
              "chiffre_affaire" : artisanToManage.chiffre_affaire,
              "presence_compte_bancaire" : artisanToManage.presence_compte_bancaire,
              "type_compte_bancaire" : artisanToManage.type_compte_bancaire,
              "regime_social" : artisanToManage.regime_social,
              "regime_travailleur" : artisanToManage.regime_travailleur,
              "regime_imposition_taxe_communale" : artisanToManage.regime_imposition_taxe_communale,
              "regime_imposition_micro_entreprise" : artisanToManage.regime_imposition_micro_entreprise,
              "comptabilite" : artisanToManage.comptabilite,
              "sexe" : "",
              "statut_matrimonial" : artisanToManage.statut_matrimonial.toString(),
              "type_document" : artisanToManage.type_document.toString(),
              "numero_piece" : artisanToManage.numero_piece,
              "piece_delivre" : artisanToManage.piece_delivre.toString(),
              "date_emission_piece" : artisanToManage.date_emission_piece,
              "niveau_etude" : artisanToManage.niveau_etude.toString(),
              "formation" : artisanToManage.formation.toString(),
              "classe" : artisanToManage.classe.toString(),
              "diplome" : artisanToManage.diplome.toString(),
              "ville_residence" : artisanToManage.commune_residence.toString(),
              "quartier_residence" : artisanToManage.quartier_residence,
              "adresse_postal" : artisanToManage.adresse_postal,
              "contact1" : artisanToManage.contact1,
              "contact2" : artisanToManage.contact2,
              "email" : artisanToManage.email,

              "photo_artisan" : uploadPhotoArtisan ? convertUploadedFile(fileUploadPhotoArtisan!) :
              photoArtisan != null ? convertPhotoToString(photoArtisan!) : "",
              "photo_cni_recto" : uploadPhotoRecto ? convertUploadedFile(fileUploadPhotoRecto!) :
              photoRecto != null ? convertPhotoToString(photoRecto!) : "",
              "photo_cni_verso" : uploadPhotoVerso ? convertUploadedFile(fileUploadPhotoVerso!) :
              photoVerso != null ? convertPhotoToString(photoVerso!) : "",
              "photo_diplome" : uploadPhotoDiplome ? convertUploadedFile(fileUploadPhotoDiplome!) :
              photoDiplome != null ? convertPhotoToString(photoDiplome!) : "",
              "photo_autre" : uploadPhotoAutre ? convertUploadedFile(fileUploadPhotoAutre!) :
              photoAutre != null ? convertPhotoToString(photoAutre!) : "",

              "longitude" : artisanToManage.id == 0 ? longitude.toString() : artisanToManage.longitude.toString(),
              "latitude" : artisanToManage.id == 0 ? latitude.toString() : artisanToManage.latitude.toString(),
              "crm" : artisanToManage.crm,
              "departement" : artisanToManage.departement,
              "sous_pref" : artisanToManage.sous_prefecture,
              "activite_principale" : artisanToManage.activite_principale,
              "activite_secondaire" : artisanToManage.activite_secondaire,
              "raison_social" : artisanToManage.raison_social,
              "sigle" : artisanToManage.sigle,
              "date_creation" : artisanToManage.date_creation,
              "ville_commune" : artisanToManage.commune_activite.toString(),
              "quartier" : artisanToManage.quartier_activite_id,
              "niveau_equipement" : artisanToManage.niveau_equipement.toString(),
              "rccm" : artisanToManage.rccm,
              "salarie_homme" : 0,
              "salarie_femme" : 0,
              "auxiliaire_homme" : 0,
              "auxiliaire_femme" : 0,
              "apprenti_homme" : 0,
              "apprenti_femme" : 0,
              "statut_artisan" : artisanToManage.statut_artisan,
              "numero_registre" : artisanToManage.numero_registre,
              "livraison_carte" : artisanToManage.livraisonCarte == 1 ? true : false,
              "optin_mail": artisanToManage.optinMail == 1 ? true : false,
              "optin_sms": artisanToManage.optinSms == 1 ? true : false,
              "optin_whatsapp": 0,
              "regime_fiscal": artisanToManage.regimeFiscal,
              "qualification": artisanToManage.qualification,
              "nni": artisanToManage.nni
            })
        ).timeout(const Duration(seconds: timeOutValueEntite));

        if (response.statusCode == 200) {
          MessageResponse reponse = MessageResponse.fromJson(
              json.decode(response.body));
          Artisan artisan = Artisan(
              id: artisanToManage.id == 0 ? reponse.id : artisanToManage.id,
              nom: artisanToManage.nom,
              prenom: artisanToManage.prenom,
              civilite: artisanToManage.civilite,
              date_naissance: artisanToManage.date_naissance,
              numero_registre: artisanToManage.numero_registre,
              lieu_naissance_autre: artisanToManage.lieu_naissance_autre,
              lieu_naissance: artisanToManage.lieu_naissance,
              nationalite: artisanToManage.nationalite,
              statut_matrimonial: artisanToManage.statut_matrimonial,
              type_document: artisanToManage.type_document,
              niveau_etude: artisanToManage.niveau_etude,
              formation: artisanToManage.formation,
              classe: artisanToManage.classe,
              diplome: artisanToManage.diplome,
              commune_residence: artisanToManage.commune_residence,
              activite: artisanToManage.activite,
              sexe: '',
              numero_piece: artisanToManage.numero_piece,
              piece_delivre: artisanToManage.piece_delivre,
              date_emission_piece: artisanToManage.date_emission_piece,
              metier: artisanToManage.metier,
              quartier_residence: artisanToManage.quartier_residence,
              adresse_postal: artisanToManage.adresse_postal,
              contact1: artisanToManage.contact1,
              contact2: artisanToManage.contact2,
              email: artisanToManage.email,
              photo_artisan: checkPhotoArtisan(),
              photo_cni_recto: factoriseDocumentProcessing(photoRectoController, uploadPhotoRecto, fileUploadPhotoRecto, photoRecto, 3),
              photo_cni_verso: factoriseDocumentProcessing(photoVersoController, uploadPhotoVerso, fileUploadPhotoVerso, photoVerso, 4),
              photo_diplome: factoriseDocumentProcessing(photoDiplomeController, uploadPhotoDiplome, fileUploadPhotoDiplome, photoDiplome, 2),
              photoAutre: factoriseDocumentProcessing(photoAutreController, uploadPhotoAutre, fileUploadPhotoAutre, photoAutre, 5),
              date_expiration_carte: '',
              statut_kyc: artisanToManage.statut_kyc,
              statut_paiement: artisanToManage.statut_paiement,
              longitude: artisanToManage.id == 0 ? longitude : artisanToManage.longitude,
              latitude: artisanToManage.id == 0 ? latitude : artisanToManage.latitude,
              regime_social: artisanToManage.regime_social,
              regime_travailleur: artisanToManage.regime_travailleur,
              regime_imposition_taxe_communale: artisanToManage.regime_imposition_taxe_communale,
              regime_imposition_micro_entreprise: artisanToManage.regime_imposition_micro_entreprise,
              comptabilite: artisanToManage.comptabilite,
              chiffre_affaire: artisanToManage.chiffre_affaire,
              cnps: artisanToManage.cnps,
              cmu: artisanToManage.cmu,
              presence_compte_bancaire: artisanToManage.presence_compte_bancaire,
              type_compte_bancaire: artisanToManage.type_compte_bancaire,
              crm: artisanToManage.crm,
              departement: artisanToManage.departement,
              sous_prefecture: artisanToManage.sous_prefecture,

              activite_principale: artisanToManage.activite_principale,
              activite_secondaire: artisanToManage.activite_secondaire,
              raison_social: artisanToManage.raison_social,
              sigle: artisanToManage.sigle,
              date_creation: artisanToManage.date_creation,
              commune_activite: artisanToManage.commune_activite,
              quartier_activite: artisanToManage.quartier_activite,
              rccm: artisanToManage.rccm,
              niveau_equipement: artisanToManage.niveau_equipement,
              millisecondes: artisanToManage.millisecondes,
              quartier_activite_id: artisanToManage.quartier_activite_id,
              statut_artisan: artisanToManage.statut_artisan,
              livraisonCarte: artisanToManage.livraisonCarte,
              optinMail: artisanToManage.optinMail,
              optinSms: artisanToManage.optinSms,
              optinWhatsapp: artisanToManage.optinWhatsapp,
              regimeFiscal: artisanToManage.regimeFiscal,
              qualification: artisanToManage.qualification,
              statutLivraison: artisanToManage.id == 0 ? 0 : artisanToManage.statutLivraison,
              print: artisanToManage.print,
              synchronized: 1,
              confirmationLivraison: artisanToManage.confirmationLivraison,
              photoSignatureLivraison: artisanToManage.photoSignatureLivraison,
              nni: artisanToManage.nni
          );
          if(setOriginFromCallArtisan == 0) {
            if(artisanToManage.id == 0){
              artisanControllerX.addItem(artisan);
              // Add new Line to 'enrolementPaiement
              enrolementPaiementControllerX.addItem(
                EnrolementPaiement(id: 0,
                    millisecondes: DateTime.now().millisecondsSinceEpoch,
                    montant: 0)
              );
            }
            else{
              artisanControllerX.updateData(artisan);
            }
            // Dernière opération :
            derniereOperationControllerX.addItem(
                DerniereOperation(id: 0,
                    libelle: '${artisan.nom} ${artisan.prenom}',
                    detail: artisan.contact1,
                    action: artisanToManage.id == 0 ? 0 : 1,
                    requesterId: artisan.id,
                    millisecondes: DateTime.now().millisecondsSinceEpoch,
                    requesterType: 'ART')
            );
          }
          else{
            // Update StatsBeanManager :
            var tampStats = statsBeanManager;
            statsBeanManager = StatsBeanManager(
                id: artisan.id,
                nom: '${artisan.nom} ${artisan.prenom}',
                contact: artisan.contact1,
                datenaissance: artisan.date_naissance,
                metier: lesMetiers.where((l) => l.id == artisan.metier).first.libelle,
                paiement: tampStats.paiement,
                commune: lesCommunes.where((c) => c.id == artisan.commune_residence).first.libelle,
                type: tampStats.type,
                image: tampStats.image,
                datenrolement: tampStats.datenrolement,
                quartier: artisan.quartier_residence,
                amende: tampStats.amende,
                latitude: tampStats.latitude,
                longitude: tampStats.longitude,
                montant: tampStats.montant,
                statutLivraison: tampStats.statutLivraison,
                confirmationLivraison: tampStats.confirmationLivraison,
                livraisonCarte: tampStats.livraisonCarte,
                totalApprenti: tampStats.totalApprenti,
                totalCompagnon: tampStats.totalCompagnon,
                totalProcesVerbal: tampStats.totalProcesVerbal
            );
            // Reset :
            setOriginFromCallArtisan = 0;
          }
          // Refresh :
          artisanToManage = artisan;
          flagSendData = false;
        }
        else if(response.statusCode == 404){
          displayToast("Cet ARTISAN ou l'une de ses informations existe déjà  !");
        }
        else if(response.statusCode == 500){
          MessageResponse reponse = MessageResponse.fromJson(
              json.decode(response.body));
          displayToast('Erreur survenue : ${reponse.message}');
        }
        else{
          displayToast("Impossible de transmettre les données de l'Artisan !");
        }
      }
      on ClientException catch(e){
        displayToast("Enregistrement impossible. Veuillez vérifier votre connexion !");
      }
      on TimeoutException catch(e){
        displayToast("Impossible d'enregistrer la donnée. Le serveur a mis trop de temps à répondre !");
      }
      catch (e) {
        //persistLocally();
        displayToast("Enregistrement impossible, une erreur est survenue : $e");
      } finally {
        streamGps = false;
        flagServerResponse = false;
      }
    }
    else{
      // Offline
      persistLocally();
      streamGps = false;
      flagServerResponse = false;
    }
  }

  // Perist LOCALLY :
  void persistLocally(){
    //
    var listeTampon = artisanControllerX.data;
    // Order by DESCENDING order based on ID :
    listeTampon.sort((a,b) => b.id.compareTo(a.id));
    var dateTime = DateTime.now();

    Artisan artisan = Artisan(
        id: (listeTampon.first.id + int.parse('${dateTime.year}${dateTime.minute}')),
        nom: artisanToManage.nom,
        prenom: artisanToManage.prenom,
        civilite: artisanToManage.civilite,
        date_naissance: artisanToManage.date_naissance,
        numero_registre: artisanToManage.numero_registre,
        lieu_naissance_autre: artisanToManage.lieu_naissance_autre,
        lieu_naissance: artisanToManage.lieu_naissance,
        nationalite: artisanToManage.nationalite,
        statut_matrimonial: artisanToManage.statut_matrimonial,
        type_document: artisanToManage.type_document,
        niveau_etude: artisanToManage.niveau_etude,
        formation: artisanToManage.formation,
        classe: artisanToManage.classe,
        diplome: artisanToManage.diplome,
        commune_residence: artisanToManage.commune_residence,
        activite: artisanToManage.activite,
        sexe: '',
        numero_piece: artisanToManage.numero_piece,
        piece_delivre: artisanToManage.piece_delivre,
        date_emission_piece: artisanToManage.date_emission_piece,
        metier: artisanToManage.metier,
        quartier_residence: artisanToManage.quartier_residence,
        adresse_postal: artisanToManage.adresse_postal,
        contact1: artisanToManage.contact1,
        contact2: artisanToManage.contact2,
        email: artisanToManage.email,
        photo_artisan: checkPhotoArtisan(),
        photo_cni_recto: factoriseDocumentProcessing(photoRectoController, uploadPhotoRecto, fileUploadPhotoRecto, photoRecto, 3),
        photo_cni_verso: factoriseDocumentProcessing(photoVersoController, uploadPhotoVerso, fileUploadPhotoVerso, photoVerso, 4),
        photo_diplome: factoriseDocumentProcessing(photoDiplomeController, uploadPhotoDiplome, fileUploadPhotoDiplome, photoDiplome, 2),
        photoAutre: factoriseDocumentProcessing(photoAutreController, uploadPhotoAutre, fileUploadPhotoAutre, photoAutre, 5),
        date_expiration_carte: '',
        statut_kyc: artisanToManage.statut_kyc,
        statut_paiement: artisanToManage.statut_paiement,
        longitude: artisanToManage.id == 0 ? longitude : artisanToManage.longitude,
        latitude: artisanToManage.id == 0 ? latitude : artisanToManage.latitude,
        regime_social: artisanToManage.regime_social,
        regime_travailleur: artisanToManage.regime_travailleur,
        regime_imposition_taxe_communale: artisanToManage.regime_imposition_taxe_communale,
        regime_imposition_micro_entreprise: artisanToManage.regime_imposition_micro_entreprise,
        comptabilite: artisanToManage.comptabilite,
        chiffre_affaire: artisanToManage.chiffre_affaire,
        cnps: artisanToManage.cnps,
        cmu: artisanToManage.cmu,
        presence_compte_bancaire: artisanToManage.presence_compte_bancaire,
        type_compte_bancaire: artisanToManage.type_compte_bancaire,
        crm: artisanToManage.crm,
        departement: artisanToManage.departement,
        sous_prefecture: artisanToManage.sous_prefecture,

        activite_principale: artisanToManage.activite_principale,
        activite_secondaire: artisanToManage.activite_secondaire,
        raison_social: artisanToManage.raison_social,
        sigle: artisanToManage.sigle,
        date_creation: artisanToManage.date_creation,
        commune_activite: artisanToManage.commune_activite,
        quartier_activite: artisanToManage.quartier_activite,
        rccm: artisanToManage.rccm,
        niveau_equipement: artisanToManage.niveau_equipement,
        millisecondes: artisanToManage.millisecondes,
        quartier_activite_id: artisanToManage.quartier_activite_id,
        statut_artisan: artisanToManage.statut_artisan,
        livraisonCarte: artisanToManage.livraisonCarte,
        optinMail: artisanToManage.optinMail,
        optinSms: artisanToManage.optinSms,
        optinWhatsapp: artisanToManage.optinWhatsapp,
        regimeFiscal: artisanToManage.regimeFiscal,
        qualification: artisanToManage.qualification,
        statutLivraison: artisanToManage.id == 0 ? 0 : artisanToManage.statutLivraison,
        print: artisanToManage.print,
        synchronized: 0, // Means to SYNCHRONIZE
        confirmationLivraison: artisanToManage.confirmationLivraison,
        photoSignatureLivraison: artisanToManage.photoSignatureLivraison,
      nni: artisanToManage.nni
    );
    // KEEP :
    artisanControllerX.addItem(artisan);
    // Force below :
    flagSendData = false;
    displayToastShort("Sauvegarde Offline !");
  }

  Widget _buildUI(){
    if(_cameraController == null || _cameraController?.value.isInitialized == false){
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    return SingleChildScrollView(
      child: PopScope(
        canPop: checkActionsBeforePop(),
          child: Column(
              children: photoDocuments()
          )
      )
    );
  }

  bool checkActionsBeforePop(){
    if(stepForPhoto > 0){
      return false;
    }
    else if(streamGps){
      return false;
    }
    else {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(artisanToManage.id == 0 ? 'Nouvel Artisan' : 'Modification Artisan'),
          /*actions: [
            IconButton(
                onPressed: () {
                  setState(() {
                    switchUploadFile = !switchUploadFile;
                    // Reset :
                    fileUploadPhotoArtisan = null;
                    uploadPhotoArtisan = false;
                  });
                },
                icon: Icon(switchUploadFile ? Icons.file_upload : Icons.file_upload_outlined, color: Colors.brown)
            )
          ],*/
        ),
        body: _buildUI()
    );
  }

}

