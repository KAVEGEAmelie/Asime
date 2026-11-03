import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/donnees.dart';
import '../../shared/widgets/elements.dart';
import '../commandes/commandes_depot.dart';

/// Une cellule CSV : entre guillemets si elle contient un séparateur.
String _cellule(Object? valeur) {
  final texte = valeur?.toString() ?? '';
  if (!texte.contains(RegExp('[;"\n\r]'))) return texte;
  return '"${texte.replaceAll('"', '""')}"';
}

/// Point-virgule et BOM UTF-8 : le fichier s'ouvre tel quel dans Excel en français.
String csv(List<String> entetes, Iterable<List<Object?>> lignes) {
  final buffer = StringBuffer('﻿')..writeln(entetes.map(_cellule).join(';'));
  for (final ligne in lignes) {
    buffer.writeln(ligne.map(_cellule).join(';'));
  }
  return buffer.toString();
}

/// Cahier §10.2 — commandes, clientes et paiements en CSV, partagés par WhatsApp ou e-mail.
Future<void> exporterDonnees({required String nomBoutique}) async {
  final d = Donnees.instance.actuel;
  final comptes = d.comptes;
  final date = DateFormat('yyyy-MM-dd HH:mm');
  String quand(DateTime t) => date.format(t.toLocal());

  final commandes = csv(
    ['Numéro', 'Date', 'Cliente', 'Statut', 'Remise', 'Adresse', 'Articles', 'Frais de livraison', 'Total', 'Reste dû', 'Note'],
    [
      for (final c in [...d.commandes]..sort((a, b) => a.createdAt.compareTo(b.createdAt)))
        [
          c.numero,
          quand(c.createdAt),
          d.cliente(c.clienteId)?.nom ?? 'Sans nom',
          libellesStatut[c.statut],
          libellesRemise[c.remise],
          c.adresse,
          d.lignesDe(c.id).map((l) => '${l.quantite} x ${l.nomProduit} (${l.prixUnitaire})').join(', '),
          c.fraisLivraison,
          c.total,
          c.statut == 'annulee' ? 0 : comptes.resteDu(c),
          c.note,
        ],
    ],
  );

  final clientes = csv(
    ['Nom', 'Téléphone', 'Commandes', 'Te doit', 'Note', 'Cliente depuis'],
    [
      for (final c in d.clientes)
        [
          c.nom,
          c.telephone,
          d.commandes.where((k) => k.clienteId == c.id && k.statut != 'annulee').length,
          comptes.solde(c.id),
          c.note,
          quand(c.createdAt),
        ],
    ],
  );

  final paiements = csv(
    ['Date', 'Cliente', 'Montant', 'Moyen', 'Commande'],
    [
      for (final p in [...d.paiements]..sort((a, b) => a.payeLe.compareTo(b.payeLe)))
        [
          quand(p.payeLe),
          d.cliente(p.clienteId)?.nom ?? 'Sans nom',
          p.montant,
          moyensPaiement[p.moyen] ?? p.moyen,
          d.commandes.where((c) => c.id == p.commandeId).firstOrNull?.numero,
        ],
    ],
  );

  final dossier = Directory('${(await getTemporaryDirectory()).path}/export');
  if (await dossier.exists()) await dossier.delete(recursive: true);
  await dossier.create();
  final jour = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final fichiers = <XFile>[];
  for (final (nom, contenu) in [('commandes', commandes), ('clientes', clientes), ('paiements', paiements)]) {
    final f = File('${dossier.path}/asime-$nom-$jour.csv');
    await f.writeAsString(contenu, encoding: utf8);
    fichiers.add(XFile(f.path, mimeType: 'text/csv'));
  }

  await SharePlus.instance.share(ShareParams(
    files: fichiers,
    subject: 'Mes données Asime — $nomBoutique',
    text: 'Export Asime du $jour : commandes, clientes et paiements.',
  ));
}
