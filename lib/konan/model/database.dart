import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';


class DatabaseHelper {

  // This is the actual database filename that is saved in the docs directory.
  static const _databaseName = "cmci.db";

  // Increment this version when you need to change the schema.
  static final _databaseVersion = 11;


  // Make this a singleton class.
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // Only allow a single open connection to the database.
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // open the database
  _initDatabase() async {
    // The path_provider plugin gets the right directory for Android or iOS.
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    // Open the database. Can also add an onUpdate callback parameter.
    return await openDatabase(path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade
    );
  }

  Future _onCreate(Database db, int newVersion) async {
    for (int version = 0; version < newVersion; version++) {
      await _performDbOperationsVersionWise(db, version + 1);
    }
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    for (int version = oldVersion; version < newVersion; version++) {
      await _performDbOperationsVersionWise(db, version + 1);
    }
  }

  _performDbOperationsVersionWise(Database db, int version) async {
    switch (version) {

      case 1:
        await _createDatabase(db);
        break;

    case 2:
        await _addStatutLivraisonArtisan(db);
        break;

      case 3:
        await _addPrintColumnToArtisan(db);
        break;

      case 4:
        await _addPrintColumnToUser(db);
        break;

      case 5:
        await _addQualificationColumnToEntreprise(db);
        break;

      case 6:
        await _addActionTerrainTable(db);
        break;

      case 7:
        await _addSynchronizedToArtisanTable(db);
        break;

      case 8:
        await _addLivraisonColumnsToEntitiesTable(db);
        break;

      case 9:
        await _addCoGerantObjects(db);
        break;

      case 10:
        await _addEnrolementPaiement(db);
        break;

      case 11:
        await _addNni(db);
        break;

      default:
        // todo
        break;
    }
  }

  Future _addStatutLivraisonArtisan(Database db) async {
    await db.execute('ALTER TABLE artisan ADD COLUMN statut_livraison INTEGER');
    // Init that :
    await db.execute('UPDATE artisan SET statut_livraison = 0');
  }

  Future _addPrintColumnToArtisan(Database db) async {
    await db.execute('ALTER TABLE artisan ADD COLUMN print INTEGER');
    await db.execute('UPDATE artisan SET print = 0');
  }

  Future _addPrintColumnToUser(Database db) async {
    await db.execute('ALTER TABLE user ADD COLUMN crm INTEGER');
    await db.execute('UPDATE user SET crm = -1');
  }

  Future _addQualificationColumnToEntreprise(Database db) async {
    await db.execute('ALTER TABLE entreprise ADD COLUMN qualification TEXT');
    await db.execute("UPDATE entreprise SET qualification = ''");
  }

  Future _addActionTerrainTable(Database db) async {
    await db.execute('CREATE TABLE action_terrain (id INTEGER PRIMARY KEY, '
        'actif INTEGER, commune_id INTEGER, quartier_id INTEGER)');
  }

  Future _addSynchronizedToArtisanTable(Database db) async {
    await db.execute('ALTER TABLE artisan ADD COLUMN synchronized integer');
    await db.execute("UPDATE artisan SET synchronized = 1");
  }

  Future _addLivraisonColumnsToEntitiesTable(Database db) async {
    // ARTISAN
    await db.execute('ALTER TABLE artisan ADD COLUMN confirmation_livraison integer');
    await db.execute('ALTER TABLE artisan ADD COLUMN photo_signature_livraison TEXT');
    await db.execute("UPDATE artisan SET confirmation_livraison = 0");
    await db.execute("UPDATE artisan SET photo_signature_livraison = ''");

    // APPRENTI :
    await db.execute('ALTER TABLE apprenti ADD COLUMN statut_livraison integer');
    await db.execute('ALTER TABLE apprenti ADD COLUMN confirmation_livraison integer');
    await db.execute('ALTER TABLE apprenti ADD COLUMN photo_signature_livraison TEXT');
    await db.execute("UPDATE apprenti SET statut_livraison = 0");
    await db.execute("UPDATE apprenti SET confirmation_livraison = 0");
    await db.execute("UPDATE apprenti SET photo_signature_livraison = ''");

    // COMPAGNON :
    await db.execute('ALTER TABLE compagnon ADD COLUMN statut_livraison integer');
    await db.execute('ALTER TABLE compagnon ADD COLUMN confirmation_livraison integer');
    await db.execute('ALTER TABLE compagnon ADD COLUMN photo_signature_livraison TEXT');
    await db.execute("UPDATE compagnon SET statut_livraison = 0");
    await db.execute("UPDATE compagnon SET confirmation_livraison = 0");
    await db.execute("UPDATE compagnon SET photo_signature_livraison = ''");

    // ENTREPRISE :
    await db.execute('ALTER TABLE entreprise ADD COLUMN statut_livraison integer');
    await db.execute('ALTER TABLE entreprise ADD COLUMN confirmation_livraison integer');
    await db.execute('ALTER TABLE entreprise ADD COLUMN photo_signature_livraison TEXT');
    await db.execute("UPDATE entreprise SET statut_livraison = 0");
    await db.execute("UPDATE entreprise SET confirmation_livraison = 0");
    await db.execute("UPDATE entreprise SET photo_signature_livraison = ''");
  }

  Future _addCoGerantObjects(Database db) async {
    // CO_GERANT
    await db.execute('CREATE TABLE co_gerant (id INTEGER PRIMARY KEY, '
        'civilite TEXT, nom TEXT, prenom TEXT, date_naissance TEXT, lieu_naissance INTEGER,'
        'lieu_naissance_autre TEXT, nationalite INTEGER, statut_matrimonial INTEGER, type_document INTEGER,'
        'numero_piece TEXT, piece_delivre INTEGER, date_emission_piece TEXT, commune_residence INTEGER,'
        'quartier_residence TEXT, adresse_postal TEXT, contact1 TEXT, contact2 TEXT, email TEXT,'
        'qualification TEXT, livraison_carte integer, piece_identite_recto TEXT, piece_identite_verso TEXT,'
        'optin_mail int, optin_sms int, optin_whatsapp int, signature TEXT)');
    // GERANT_ENTREPRISE
    await db.execute('CREATE TABLE gerant_entreprise (id INTEGER PRIMARY KEY,'
        'actif integer, co_gerant INTEGER, entreprise INTEGER)');
    // Requete_SQL
    await db.execute('CREATE TABLE requete_sql (id INTEGER PRIMARY KEY, phrase TEXT, requete TEXT)');
  }

  Future _addEnrolementPaiement(Database db) async {
    // enrolement_paiement
    await db.execute('CREATE TABLE enrolement_paiement (id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'millisecondes INTEGER, montant INTEGER)');
    await db.execute('CREATE TABLE derniere_operation (id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'libelle TEXT, detail TEXT, action INTEGER, requester_id INTEGER, requester_type TEXT, millisecondes INTEGER)');
  }

  Future _addNni(Database db) async {
    // enrolement_paiement
    await db.execute('ALTER TABLE artisan ADD COLUMN nni TEXT');
  }

  Future _createDatabase(Database db) async {
    await db.execute('CREATE TABLE crm (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE pays (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE statut_matrimonial (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE type_compte_bancaire (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE type_document (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE niveau_etude (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE classe (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE diplome (id INTEGER PRIMARY KEY, libelle TEXT)');
    await db.execute('CREATE TABLE metier (id INTEGER PRIMARY KEY, libelle TEXT)');

    await db.execute('CREATE TABLE departement (id INTEGER PRIMARY KEY, libelle TEXT, idx integer)');
    await db.execute('CREATE TABLE sous_prefecture (id INTEGER PRIMARY KEY, libelle TEXT, idx integer)');
    await db.execute('CREATE TABLE commune (id INTEGER PRIMARY KEY, libelle TEXT, idx integer)');
    await db.execute('CREATE TABLE user (id INTEGER PRIMARY KEY, nom TEXT, email TEXT, pwd TEXT, jwt TEXT, profil TEXT,'
        'milliseconds INTEGER)');

    await db.execute('CREATE TABLE quartier (id INTEGER PRIMARY KEY, libelle TEXT, idx integer)');
    await db.execute('CREATE TABLE parametre (id INTEGER PRIMARY KEY, topic_subscription integer, param1 integer,'
        'param2 integer, param3 TEXT)');

    await db.execute('CREATE TABLE artisan (id INTEGER PRIMARY KEY, nom TEXT, prenom TEXT, contact1 TEXT, contact2 TEXT,'
        'email TEXT, numero_registre TEXT, lieu_naissance_autre TEXT, lieu_naissance INTEGER, civilite TEXT, date_naissance TEXT,'
        'nationalite INTEGER, statut_matrimonial INTEGER, type_document INTEGER, niveau_etude INTEGER, formation INTEGER, classe INTEGER, '
        'diplome INTEGER, commune_residence INTEGER, activite INTEGER, sexe TEXT, numero_piece TEXT, piece_delivre INTEGER, date_emission_piece TEXT,'
        'metier INTEGER, quartier_residence TEXT, adresse_postal TEXT, photo_artisan TEXT, photo_cni_recto TEXT, photo_cni_verso TEXT, photo_diplome TEXT,'
        'date_expiration_carte TEXT, statut_kyc INTEGER, statut_paiement INTEGER, longitude REAL, latitude REAL, regime_social INTEGER, regime_travailleur INTEGER,'
        'regime_imposition_taxe_communale INTEGER, regime_imposition_micro_entreprise INTEGER, comptabilite INTEGER, chiffre_affaire INTEGER, cnps TEXT, cmu TEXT,'
        'presence_compte_bancaire INTEGER, type_compte_bancaire INTEGER, crm INTEGER, departement INTEGER, sous_prefecture INTEGER,'
        'activite_principale INTEGER, activite_secondaire TEXT,'
        'raison_social TEXT, sigle TEXT, date_creation TEXT, commune_activite INTEGER, quartier_activite TEXT,'
        'rccm TEXT, niveau_equipement INTEGER, millisecondes INTEGER, quartier_activite_id INTEGER, statut_artisan INTEGER,'
        'livraison_carte integer, optin_mail integer, optin_sms integer, optin_whatsapp integer, photo_autre TEXT, '
        'qualification TEXT, regime_fiscal integer)');

    await db.execute('CREATE TABLE apprenti (id INTEGER PRIMARY KEY, nom TEXT, prenom TEXT, contact1 TEXT, contact2 TEXT,'
        'email TEXT, numero_immatriculation TEXT, lieu_naissance_autre TEXT, lieu_naissance INTEGER, civilite TEXT, date_naissance TEXT,'
        'nationalite INTEGER, sexe TEXT, type_document INTEGER, niveau_etude INTEGER, metier INTEGER, classe INTEGER, '
        'diplome INTEGER, date_debut_apprentissage TEXT, commune_residence INTEGER, quartier_residence TEXT, adresse_postal TEXT, date_emission_piece TEXT,'
        'numero_piece TEXT, piece_delivre INTEGER, photo TEXT, photo_cni_recto TEXT, photo_cni_verso TEXT,'
        'statut_kyc INTEGER, statut_paiement INTEGER, longitude REAL, latitude REAL, a_suivi_formation INTEGER, centre_formation_metier TEXT, '
        'intitule_formation_metier TEXT, formation_metier_terminee INTEGER, diplome_obtenu_metier TEXT, cnps TEXT, cmu TEXT,'
        'artisan_id INTEGER, entreprise_id INTEGER, millisecondes INTEGER, statut_apprenti integer, livraison_carte integer, '
        'optin_mail integer, optin_sms integer, optin_whatsapp integer, photo_autre TEXT)');

    await db.execute('CREATE TABLE compagnon (id INTEGER PRIMARY KEY, nom TEXT, prenom TEXT, contact1 TEXT, contact2 TEXT,'
        'email TEXT, numero_immatriculation TEXT, lieu_naissance_autre TEXT, lieu_naissance INTEGER, civilite TEXT, date_naissance TEXT,'
        'nationalite INTEGER, sexe TEXT, type_document INTEGER, niveau_etude INTEGER, specialite INTEGER, classe INTEGER, '
        'diplome INTEGER, apprentissage_metier INTEGER, date_debut_compagnonnage TEXT, commune_residence INTEGER, quartier_residence TEXT, adresse_postal TEXT, date_emission_piece TEXT,'
        'numero_piece TEXT, piece_delivre INTEGER, photo TEXT, photo_cni_recto TEXT, photo_cni_verso TEXT, photo_diplome TEXT,'
        'statut_kyc INTEGER, statut_paiement INTEGER, longitude REAL, latitude REAL, cnps TEXT, cmu TEXT, artisan_id INTEGER, entreprise_id INTEGER,'
        'millisecondes INTEGER, statut_compagnon integer, livraison_carte integer,'
        'optin_mail integer, optin_sms integer, optin_whatsapp integer, photo_autre TEXT)');

    await db.execute('CREATE TABLE entreprise (id INTEGER PRIMARY KEY, crm INTEGER, departement INTEGER,'
        'sous_prefecture INTEGER, civilite TEXT, nom TEXT, prenom TEXT, date_naissance TEXT, lieu_naissance INTEGER,'
        'lieu_naissance_autre TEXT, nationalite INTEGER, statut_matrimonial INTEGER, type_document INTEGER,'
        'numero_piece TEXT, piece_delivre INTEGER, date_emission_piece TEXT, commune_residence INTEGER,'
        'quartier_residence TEXT, adresse_postal TEXT, contact1 TEXT, contact2 TEXT, email TEXT,'
        'forme_juridique INTEGER, activite_principale INTEGER, activite_secondaire INTEGER, denomination TEXT,'
        'sigle TEXT, date_creation TEXT, objet_social TEXT, rccm TEXT, date_rccm TEXT, capital_social INTEGER,'
        'regime_fiscal INTEGER, duree_personne_morale INTEGER, cnps_entreprise TEXT, compte_contribuable TEXT,'
        'total_associe INTEGER, commune_siege INTEGER, quartier_siege TEXT, lot TEXT, telephone TEXT,'
        'statut_kyc INTEGER, statut_paiement INTEGER, longitude REAL, latitude REAL, millisecondes INTEGER,'
        'quartier_siege_id integer, livraison_carte integer,'
        'photo_cni_recto TEXT, photo_cni_verso TEXT, photo_registre_commerce TEXT, photo_dfe TEXT)');
  }
}