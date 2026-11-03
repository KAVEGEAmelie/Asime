import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/donnees.dart';
import '../connexion/connexion.dart';

/// Limites de l'offre Gratuite (cahier §10.4 et §11) : 15 produits, 30 commandes par mois.
/// Consulter et encaisser restent toujours possibles.
abstract final class Limites {
  static const produits = 15;
  static const commandesParMois = 30;

  static bool get gratuit => Connexion.instance.abonnementConnu.offre == 'gratuit';

  /// Commandes du mois en cours (heure de Lomé = UTC), hors annulées : le même compte que le menu public.
  static int commandesDuMois(List<Commande> commandes, DateTime maintenant) => commandes
      .where(
          (c) => c.statut != 'annulee' && c.createdAt.year == maintenant.year && c.createdAt.month == maintenant.month)
      .length;

  /// Vrai si la vendeuse peut créer un produit ; sinon propose Pro.
  static Future<bool> produitPossible(BuildContext context) async {
    if (!gratuit || Donnees.instance.actuel.produits.length < produits) return true;
    await proposerPro(
      context,
      titre: 'Tu as atteint 15 produits',
      texte: 'L\'offre Gratuite permet 15 produits. Avec Pro, ajoute autant de produits que tu veux.',
    );
    return false;
  }

  /// Vrai si la vendeuse peut enregistrer une commande ; sinon propose Pro.
  static Future<bool> commandePossible(BuildContext context) async {
    if (!gratuit || commandesDuMois(Donnees.instance.actuel.commandes, maintenant()) < commandesParMois) return true;
    await proposerPro(
      context,
      titre: '30 commandes ce mois-ci, bravo !',
      texte: 'L\'offre Gratuite permet 30 commandes par mois. Avec Pro, enregistre toutes tes commandes '
          'sans limite. Tu peux toujours consulter et encaisser les commandes déjà faites.',
    );
    return false;
  }

  /// Fenêtre « Passe à Pro » : avantages de l'offre et bouton de paiement.
  static Future<void> proposerPro(BuildContext context, {required String titre, required String texte}) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.creme,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: const BoxDecoration(color: AppColors.mangueDoux, shape: BoxShape.circle),
                  child: const Icon(Icons.workspace_premium_rounded, size: 34, color: AppColors.mangueTexte),
                ),
                Text(titre, style: AppText.section, textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text(texte, style: AppText.corps.copyWith(color: AppColors.gris), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                for (final avantage in const [
                  'Produits et commandes illimités',
                  'Image pour ton statut WhatsApp',
                  'Export de tes données',
                  'Menu sans la mention « Fait avec Asime »',
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 20, color: AppColors.feuille),
                        const SizedBox(width: 10),
                        Expanded(child: Text(avantage, style: AppText.corps)),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.mangue, foregroundColor: AppColors.encre),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Le paiement par Mixx et Moov arrive bientôt.')),
                      );
                    },
                    child: const Text('Passer à Pro'),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Plus tard', style: AppText.bouton.copyWith(color: AppColors.gris)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
