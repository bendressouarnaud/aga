import 'dart:convert';

import 'package:cnmci/konan/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart';

import '../main.dart';
import 'beans/user_data_statistic.dart';
import 'interface_main_widget_feature_user.dart';
import 'interface_main_widget_welcome_user.dart';
import 'objets/constants.dart';

class InterfaceDisplayingUserStatistics extends StatefulWidget {
  final int profilId;
  final int userId;
  final String nom;
  const InterfaceDisplayingUserStatistics({super.key,
    required this.profilId, required this.userId, required this.nom});

  @override
  State<InterfaceDisplayingUserStatistics> createState() => _InterfaceDisplayingUserStatistics();
}

class _InterfaceDisplayingUserStatistics extends State<InterfaceDisplayingUserStatistics> {

  //
  late Future<UserDataStatistic?> _userDataStatistic;


  // METHODS :
  @override
  void initState() {
    super.initState();

    _userDataStatistic = checkIfWeHaveData();
  }

  // Pick PAYMENT STATUS :
  Future<UserDataStatistic?> checkIfWeHaveData() async {
    try{
      var localToken = await MesServices().checkJwtExpiration();
      final url = Uri.parse('${dotenv.env['URL_BACKEND']}get-user-statistic-from-mobile/${widget.userId}');
      var response = await get(url,
          headers: {
            "Content-Type": "application/json",
            'Authorization': 'Bearer $localToken'
          }
      ).timeout(const Duration(seconds: timeOutValue));
      if(response.statusCode == 200){
        return UserDataStatistic.fromJson(
            json.decode(response.body));
      }
      else{
        return null;
      }
    }
    catch(e){
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {

    // Keep only NAME :
    var name = widget.nom.split((" "));

    return Scaffold(
        appBar: AppBar(
          title: Text('Statistiques ${name[0]}'),
        ),
        body: FutureBuilder(
            future: _userDataStatistic,
            builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot){
              if(snapshot.connectionState == ConnectionState.done && snapshot.hasData){

                UserDataStatistic? data = snapshot.data;

                return SingleChildScrollView(
                    child: Column(
                      children: [
                        InterfaceMainWidgetWelcomeUser(
                          encaissementObjectif: widget.profilId == 11 ? 350000 : 100000,
                          encaissementDuJour: data!.todayAmountPicked,
                          encaissementDuJourDHier: data!.yesterdayAmountPicked
                        ),
                        InterfaceMainWidgetFeatureUser(
                          artisanDuJour: data!.todayArtisanEnrolled,
                          artisanDuJourDHier: data!.yesterdayArtisanEnrolled,
                          artisanTotal: data!.totalArtisanEnrolled,

                          apprentiDuJour: data!.todayApprentiEnrolled,
                          apprentiDuJourDHier: data!.yesterdayApprentiEnrolled,
                          apprentiTotal: data!.totalApprentiEnrolled,

                          compagnonDuJour: data!.todayCompagnonEnrolled,
                          compagnonDuJourDHier: data!.yesterdayCompagnonEnrolled,
                          compagnonTotal: data!.totalCompagnonEnrolled,

                          entrepriseDuJour: data!.todayEntrepriseEnrolled,
                          entrepriseDuJourDHier: data!.yesterdayEntrepriseEnrolled,
                          entrepriseTotal: data!.totalEntrepriseEnrolled,

                          enrolementDuJour: data!.todayArtisanEnrolled + data!.todayApprentiEnrolled +
                              data!.todayCompagnonEnrolled + data!.todayEntrepriseEnrolled,
                          enrolementDuJourDHier: data!.yesterdayArtisanEnrolled + data!.yesterdayApprentiEnrolled +
                              data!.yesterdayCompagnonEnrolled + data!.yesterdayEntrepriseEnrolled,
                          enrolementTotal: data!.totalArtisanEnrolled + data!.totalApprentiEnrolled +
                              data!.totalCompagnonEnrolled + data!.totalEntrepriseEnrolled,
                          paiementDuJour: data!.todayPaymentProcessed,
                          paiementDuJourDHier: data!.yesterdayPaymentProcessed,
                          paiementTotal: 0,
                        )
                      ],
                    )
                );
              }
              else{
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
            }
        )
    );
  }

}