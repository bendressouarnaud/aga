import 'dart:convert';
import 'dart:math';

import 'package:cnmci/konan/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart';

import 'beans/user_data_information.dart';
import 'interface_displaying_user_statistics.dart';
import 'objets/constants.dart';

class InterfaceDisplayingUsers extends StatefulWidget {
  const InterfaceDisplayingUsers({super.key});

  @override
  State<InterfaceDisplayingUsers> createState() => _InterfaceDisplayingUsers();
}

class _InterfaceDisplayingUsers extends State<InterfaceDisplayingUsers> {

  final TextEditingController _textController = TextEditingController();
  bool requestToSearch = false;
  bool initialization = false;
  late List<UserDataInformation> _filteredList;
  late List<UserDataInformation> listeInitiale;
  

  // Pick PAYMENT STATUS :
  Future<List<UserDataInformation>> checkIfWeHaveData() async {
    try{
      var localToken = await MesServices().checkJwtExpiration();
      final url = Uri.parse('${dotenv.env['URL_BACKEND']}get-all-users-from-mobile');
      var response = await get(url,
          headers: {
            "Content-Type": "application/json",
            'Authorization': 'Bearer $localToken'
          }
      ).timeout(const Duration(seconds: timeOutValue));
      if(response.statusCode == 200){
        final List result = json.decode(response.body);
        listeInitiale = result.map((e) => UserDataInformation.fromJson(e)).toList();
        return listeInitiale;
      }
      else{
        listeInitiale = [];
        return [];
      }
    }
    catch(e){
      listeInitiale = [];
      return [];
    }
  }

  void _filterLogListBySearchText(String searchText) {
    if(searchText.length >= 3) {
      setState(() {
        _filteredList = listeInitiale
            .where(
                (data) =>
            data.name.toLowerCase().contains(searchText.trim().toLowerCase()) ||
                data.contact.contains(searchText.trim()) ||
                data.crm.toLowerCase().contains(
                    searchText.trim().toLowerCase()) ||
                data.profil.toLowerCase().contains(
                    searchText.trim().toLowerCase())
        ).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
        appBar: AppBar(
          title: !requestToSearch ? Text('Liste des utilisateurs') :
            Container(
            height: 40,
            decoration: BoxDecoration(
                color: const Color(0xffF5F5F5),
                borderRadius: BorderRadius.circular(5)),
            child: TextField(
              controller: _textController,
              decoration: InputDecoration(
                prefixIcon: IconButton(
                  icon: Icon(
                    Icons.search_rounded,
                    color: Theme.of(context).primaryColorDark,
                  ),
                  onPressed: () => FocusScope.of(context).unfocus(),
                ),
                suffixIcon: IconButton(
                    icon: Icon(
                      Icons.clear_rounded,
                      color: Theme.of(context).primaryColorDark,
                    ),
                    onPressed: () {
                      setState(() {
                        _textController.text = "";
                        _filterLogListBySearchText("");
                        requestToSearch = false;
                      });
                    }),
                hintText: 'Recherche...',
                border: InputBorder.none,
              ),
              onChanged: (value) => _filterLogListBySearchText(value),
              onSubmitted: (value) => _filterLogListBySearchText(value),
            ),
          ),
          actions: [
            Visibility(
                visible: !requestToSearch,
                child: IconButton(
                    onPressed: () {
                      if(initialization) {
                        setState(() {
                          requestToSearch = true;
                        });
                      }
                    },
                    icon: const Icon(Icons.search, color: Colors.black)
                )
            )
          ]
        ),
        body: !initialization ? FutureBuilder(
            future: Future.wait([checkIfWeHaveData()]),
            builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot){
              if(snapshot.connectionState == ConnectionState.done && snapshot.hasData){
                initialization = true;
                return SingleChildScrollView(
                    child: _buildCard(context)
                );
              }
              else{
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
            }
        )
            : SingleChildScrollView(
          child: _buildCard(context)
        )
    );
  }

  Widget _buildCard(BuildContext context){

    if(!requestToSearch) {
      if (listeInitiale.isNotEmpty) {
        _filteredList = listeInitiale.sublist(0, min(20, listeInitiale.length));
      }
      else {
        _filteredList = [];
      }
    }

    return ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        itemCount: _filteredList.length,
        itemBuilder: (BuildContext context, int index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) {
                    return InterfaceDisplayingUserStatistics(
                        profilId: _filteredList[index].profilId,
                        userId: _filteredList[index].id,
                        nom: _filteredList[index].name
                    );
                  })
              );
            },
            child: Card(
                color: Color(0xffe1e3e8),
                child: Padding(
                  padding: const EdgeInsets.all(7.0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                            TextSpan(
                                text: 'Nom : ',
                                //style: TextStyle(fontWeight: FontWeight.bold),
                                children: <TextSpan>[
                                  TextSpan(text: _filteredList[index].name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16
                                    ),
                                  )
                                ]
                            )
                        ),
                        SizedBox(
                          height: 7.0,
                        ),
                        Text.rich(
                            TextSpan(
                                text: 'Contact : ',
                                //style: TextStyle(fontWeight: FontWeight.bold),
                                children: <TextSpan>[
                                  TextSpan(text: _filteredList[index].contact,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16
                                    ),
                                  )
                                ]
                            )
                        ),
                        SizedBox(
                          height: 7.0,
                        ),
                        Text.rich(
                            TextSpan(
                                text: 'Crm : ',
                                children: <TextSpan>[
                                  TextSpan(text: _filteredList[index].crm,
                                    style: const TextStyle(
                                        fontSize: 14
                                    ),
                                  )
                                ]
                            )
                        ),
                        SizedBox(
                          height: 7.0,
                        ),
                        Text.rich(
                            TextSpan(
                                text: 'Profil : ',
                                //style: TextStyle(fontWeight: FontWeight.bold),
                                children: <TextSpan>[
                                  TextSpan(text: _filteredList[index].profil,
                                    style: const TextStyle(
                                        fontSize: 14
                                    ),
                                  )
                                ]
                            )
                        )
                      ]
                  ),
                )
            ),
          );
        }
    );
  }
}