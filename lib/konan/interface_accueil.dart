import 'dart:async';

import 'package:cnmci/konan/historique/historique_apprenti.dart';
import 'package:cnmci/konan/historique/historique_compagnon.dart';
import 'package:cnmci/konan/historique/historique_entreprise.dart';
import 'package:cnmci/konan/interface_gestion_utilisateur.dart';
import 'package:cnmci/konan/interface_serach_ia.dart';
import 'package:cnmci/konan/model/artisan.dart';
import 'package:cnmci/konan/repositories/parametre_repository.dart';
import 'package:cnmci/konan/search_entity.dart';
import 'package:cnmci/konan/widget_accueil.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../main.dart';
import 'factorise_widgets/custom_linear_progress_indicator.dart';
import 'historique/historique_artisan.dart';
import 'interface_controle_manager.dart';
import 'interface_displaying_users.dart';
import 'interface_parametre.dart';
import 'model/parametre.dart';

class InterfaceAccueil extends StatefulWidget {
  const InterfaceAccueil({Key? key}) : super(key: key);

  @override
  State<InterfaceAccueil> createState() => _InterfaceAccueil();
}

class _InterfaceAccueil extends State<InterfaceAccueil> {

  // A t t r i b u t e s  :
  late final StreamSubscription<InternetStatus> internetCheck;
  int currentPageIndex = 0;
  late BuildContext dialogContext;
  bool uploadButtonFlag = false;


  // M E T H O D S  :
  @override
  void initState() {

    internetCheck = InternetConnection().onStatusChange.listen((status) {
      // Handle internet status changes :
      switch(status){
        case InternetStatus.connected:

          // FRom there, check if we have values to SEND :
          List<Artisan> listeArtisanToSend = artisanControllerX.data.where((a) => a.synchronized == 0).toList();
          if(listeArtisanToSend.isNotEmpty){
            setState(() {
              uploadButtonFlag = true;
            });
          }
          else{
            setState(() {
              uploadButtonFlag = false;
            });
          }
          break;

        case InternetStatus.disconnected:
          break;
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();

    internetCheck.cancel();
    // Dispose of the controller when the widget is disposed.
    artisanControllerX.dispose();
    apprentiControllerX.dispose();
    compagnonControllerX.dispose();
    entrepriseControllerX.dispose();
  }

  void displayWaitingForDataPushing(List<Artisan> listeArtisanToSend, double finalDivision){
    outil.updateSynchro(true);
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

                          CustomLinearProgressIndicator(
                            listeArtisanToSend: listeArtisanToSend,
                            increment: finalDivision,
                          )
                        ],
                      )
                  )
              )
          );
        }
    );

    Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if(!outil.getSynchro()){
          timer.cancel();
          Navigator.pop(dialogContext);
          setState(() {
            uploadButtonFlag = false;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        bottomNavigationBar: NavigationBar(
            indicatorShape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                  bottomLeft: Radius.circular(30),
                )),
            onDestinationSelected: (int index) async {
              setState(() {
                currentPageIndex = index;
              });
            },
            selectedIndex: currentPageIndex,
            destinations:[
              NavigationDestination(
                selectedIcon: Icon(Icons.home), //Icon(Icons.announcement),
                icon: Icon(Icons.home_outlined),//Icon(Icons.announcement_outlined),
                label: 'Accueil',
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.person), //Icon(Icons.announcement),
                icon: Icon(Icons.person_outline),//Icon(Icons.announcement_outlined),
                label: 'Art',
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.people_alt), //Icon(Icons.announcement),
                icon: Icon(Icons.people_alt_outlined),//Icon(Icons.announcement_outlined),
                label: 'App',
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.people_outline_outlined), //Icon(Icons.announcement),
                icon: Icon(Icons.people_outline),//Icon(Icons.announcement_outlined),
                label: 'Com',
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.desk), //Icon(Icons.announcement),
                icon: Icon(Icons.desk_outlined),//Icon(Icons.announcement_outlined),
                label: 'Ent',
              )
            ]
        ),
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text(
            "Accueil",
            textAlign: TextAlign.left,
          ),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              )
          ),
          actions: [
            Visibility(
                visible: false,//globalUser!.profil == "ROLE_SUPER_ADMIN",
                child: IconButton(
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) {
                            return InterfaceGestionUtilisateur();
                          })
                      );
                    },
                    icon: const Icon(Icons.people_alt, color: Colors.brown)
                )
            ),
            Visibility(
                visible: globalUser!.profil == "ROLE_SUPER_ADMIN",
                child: IconButton(
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) {
                            return InterfaceSerachIa();
                          })
                      );
                    },
                    icon: const Icon(Icons.hotel_class_outlined, color: Colors.green)
                )
            ),
            Visibility(
                visible: globalUser!.profil == "ROLE_ADMINISTRATEUR_CONTROLE_MANAGER" ||
                    globalUser!.profil == "ROLE_SUPER_ADMIN" ||
                    globalUser!.profil == "ROLE_AGENT_CONTROLE_ASSERMENTE" ||
                    globalUser!.profil == "ROLE_AGENT_CONTROLE" ||
                    globalUser!.profil == "ROLE_AGENT_ENROLEMENT",
                child: IconButton(
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) {
                            return InterfaceControleManager();
                          })
                      );
                    },
                    icon: const Icon(Icons.bar_chart, color: Colors.brown)
                )
            ),
            Visibility(
              visible: currentPageIndex > 0,
                child: IconButton(
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) {
                            return SearchEntity(screen: currentPageIndex,);
                          })
                      );
                    },
                    icon: const Icon(Icons.search, color: Colors.black)
                )
            ),
            Visibility(
              visible: uploadButtonFlag && currentPageIndex == 0,
              child: IconButton(
                onPressed: () async {
                  List<Artisan> listeArtisanToSend = artisanControllerX.data.where((a) => a.synchronized == 0).toList();
                  if(listeArtisanToSend.isNotEmpty){
                    double firstDivision = 10 / listeArtisanToSend.length;
                    double finalDivision = firstDivision / 10;
                    displayWaitingForDataPushing(listeArtisanToSend, finalDivision);
                  }
                },
                icon: const Icon(Icons.upload, color: Colors.brown)
              )
            ),
            IconButton(
                onPressed: () async {
                  Parametre? parametre = await outil.findParameter();
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) {
                        return InterfaceParametre(parametre: parametre);
                      })
                  );
                },
                icon: const Icon(Icons.settings, color: Colors.blue)
            ),
            Visibility(
                visible: globalUser!.profil == "ROLE_SUPER_ADMIN",
                child: PopupMenuButton(
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      onTap: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                              return InterfaceDisplayingUsers();
                            })
                        );
                      },
                      child: Row(
                        children: [
                          Icon(Icons.people_alt_outlined, color: Colors.black,),
                          SizedBox(width: 20,),
                          Text('Utilisateur'),
                        ],
                      ),
                    )
                  ],
                )
            )
          ],
        ),
      body: <Widget>[
        WidgetAccueil(),
        HistoriqueArtisan(),
        HistoriqueApprenti(),
        HistoriqueCompagnon(),
        HistoriqueEntreprise()
      ][currentPageIndex]
    );
  }
}
