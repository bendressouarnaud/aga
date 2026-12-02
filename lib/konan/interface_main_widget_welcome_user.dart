import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_formatter/money_formatter.dart';

class InterfaceMainWidgetWelcomeUser extends StatelessWidget {
  InterfaceMainWidgetWelcomeUser({super.key,
    required this.encaissementObjectif,
    required this.encaissementDuJour,
    required this.encaissementDuJourDHier});

  final int encaissementDuJour;
  final int encaissementDuJourDHier;
  //int encaissementObjectif = globalUser!.profil == "ROLE_AGENT_CONTROLE_ASSERMENTE" ? 350000 : 100000 100000;
  final int encaissementObjectif;

  // This widget is the root of your application.
  bool checkDateTime(DateTime currentDateTime, DateTime fromDatabase){
    return currentDateTime.year == fromDatabase.year &&
        currentDateTime.month == fromDatabase.month &&
        currentDateTime.day == fromDatabase.day;
  }

  String formatValue(int price) {
    MoneyFormatter fmf = MoneyFormatter(amount: price.toDouble());
    //
    return fmf.output.withoutFractionDigits;
  }

  @override
  Widget build(BuildContext context) {

    int pourcentageBrutePaiement = encaissementDuJourDHier > 0 ?
    ((encaissementDuJour / encaissementDuJourDHier)*100).round() : 0;

    double bruteObjectif = encaissementObjectif > 0 ?
    (encaissementDuJour*1.0 / encaissementObjectif) : 0.0;
    int pourcentageBruteObjectif = encaissementObjectif > 0 ?
    (bruteObjectif*100).round() : 0;

    final currencyFormat = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: '',
      decimalDigits: 0,
    );

    return Container(
      margin: EdgeInsets.only(left: 10.0, right: 10.0, top: 10.0),
      child: Card(
        color: Colors.blue[900],
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Card(
                      color: Colors.black12,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: const Icon(
                            Icons.payments_rounded,
                            color: Colors.white
                        ),
                      )
                  ),

                  const SizedBox(width: 3.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total encaissé aujourd\'hui',
                        style: TextStyle(
                          color: Colors.blue[200],
                          fontSize: 11.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Montant encaissé',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 11.0,
                        ),
                      ),
                    ],
                  ),
                  //const SizedBox(width: 3.0),
                  Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(width: 10.0),
                          Card(
                            color: pourcentageBrutePaiement > 0 ? Colors.greenAccent :
                            Colors.red[100],
                            child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      pourcentageBrutePaiement > 0 ? Icons.trending_up :
                                      Icons.trending_flat_rounded,
                                      color: Colors.black45,
                                    ),
                                    SizedBox(width: 5.0),
                                    Text(
                                      '+$pourcentageBrutePaiement%',
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        color: Colors.black45,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  ],
                                )
                            ),
                          )
                        ],
                      )
                  )
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(width: 6.0, height: 40,),
                  Text.rich(
                    TextSpan(
                      text: currencyFormat.format(encaissementDuJour),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 20.0,
                      ),

                      children: [
                        TextSpan(
                          text: ' FCFA',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[200],
                            fontSize: 12.0,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 10.0),
              Container(
                padding: EdgeInsets.only(left: 10.0, right: 10.0),
                child: LinearProgressIndicator(
                  value: bruteObjectif,
                  backgroundColor: Colors.blue[800],
                  color: Colors.greenAccent,
                ),
              ),
              Container(
                  padding: EdgeInsets.only(left: 10.0, right: 10.0, top: 5.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Objectif quotidien : ${formatValue(encaissementObjectif)} FCFA',
                        style: TextStyle(
                          color: Colors.blue[100],
                          fontSize: 12.0,
                        ),
                      ),
                      Text(
                        '$pourcentageBruteObjectif% atteint',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.0,
                        ),
                      )
                    ],
                  )
              )
            ],
          )
        ),
      ),
    );
  }
}