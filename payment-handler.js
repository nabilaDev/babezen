// 🔸 Gestionnaire des paiements Stripe
// Fonctions pour mettre à jour la base de données après paiement

// 🔸 Import des services existants (ajustez selon votre structure)
// const clientService = require('../services/client-service');
// const emailService = require('../services/email-service');
// const billingService = require('../services/billing-service');

/**
 * Met à jour la base de données après un paiement réussi
 * @param {string} clientId - ID du client
 * @param {string} plan - Plan acheté (SOLO, AGENCY, TEAM, ENTREPRISE)
 * @param {object} session - Session Stripe complète
 */
async function updateClientSubscription(clientId, plan, session) {
  try {
    console.log(`🔄 Mise à jour base de données pour client ${clientId}, plan ${plan}`);
    
    // 🔸 1. Mettre à jour le plan du client
    await updateClientPlan(clientId, plan);
    
    // 🔸 2. Activer les fonctionnalités selon le plan
    const planFeatures = getPlanFeatures(plan);
    await activateClientFeatures(clientId, planFeatures);
    
    // 🔸 3. Mettre à jour les licences
    const licenses = getPlanLicenses(plan);
    await updateClientLicenses(clientId, licenses);
    
    // 🔸 4. Créer un enregistrement de facturation
    await createBillingRecord(clientId, plan, session);
    
    // 🔸 5. Envoyer email de confirmation
    await sendPaymentConfirmation(clientId, plan, session);
    
    console.log(`✅ Client ${clientId} mis à jour avec le plan ${plan}`);

    // 🔔 Emettre un évènement socket vers le front
    const { getIo } = require('../shared-storage');
    const io = getIo();
    if (io) {
      // Vous pouvez émettre vers une room spécifique si vous avez un userId/room
      // io.to(clientId).emit('subscription:updated', { clientId, plan, sessionId: session.id });
      io.emit('subscription:updated', { clientId, plan, sessionId: session.id });
      console.log('📣 socket emit: subscription:updated');
    } else {
      console.log('ℹ️ io non initialisé, aucun socket emit');
    }
    
  } catch (error) {
    console.error('❌ Erreur mise à jour base de données:', error);
    throw error;
  }
}

/**
 * Met à jour le plan du client dans la base de données
 */
async function updateClientPlan(clientId, plan) {
  try {
    console.log(`📝 Mise à jour plan client ${clientId} vers ${plan}`);
    
    // 🔸 Import du modèle Client (ajustez le chemin selon votre structure)
    const Client = require('../models/Client'); // Ajustez le chemin
    
    // 🔸 Calculer la nouvelle date limite (date actuelle + 1 mois)
    const currentDate = new Date();
    const newLimitDate = new Date(currentDate);
    newLimitDate.setMonth(newLimitDate.getMonth() + 1);
    
    // 🔸 Mise à jour MongoDB avec Promise
    const updateResult = await new Promise((resolve, reject) => {
      Client.updateOne({
        id_client: clientId
      }, {
        $set: {
          "limit_date": newLimitDate,
          "plan": plan,
          "gratuit": 0, // 🔸 Passer de gratuit à payant
          "updated_at": new Date()
        }
      }, function(err, res) {
        if (err) {
          console.error('❌ Erreur MongoDB updateClientPlan:', err);
          reject(err);
        } else if (res != null && res != undefined) {
          console.log(`✅ Plan client ${clientId} mis à jour vers ${plan} - Date limite: ${newLimitDate}`);
          resolve('done');
        } else {
          console.log(`⚠️  Client ${clientId} non trouvé ou déjà abonné`);
          resolve('subscribed');
        }
      });
    });
    
    return updateResult;
    
  } catch (error) {
    console.error('❌ Erreur mise à jour plan client:', error);
    throw error;
  }
}

/**
 * Active les fonctionnalités selon le plan
 */
async function activateClientFeatures(clientId, features) {
  try {
    console.log(`🔧 Activation fonctionnalités pour client ${clientId}:`, features);
    
    // Exemple d'implémentation :
    // await clientService.activateFeatures(clientId, features);
    
    console.log(`✅ Fonctionnalités activées pour client ${clientId}`);
  } catch (error) {
    console.error('❌ Erreur activation fonctionnalités:', error);
    throw error;
  }
}

/**
 * Met à jour les licences du client
 */
async function updateClientLicenses(clientId, licenses) {
  try {
    console.log(`📊 Mise à jour licences pour client ${clientId}:`, licenses);
    
    // Exemple d'implémentation :
    // await clientService.updateLicenses(clientId, licenses);
    
    console.log(`✅ Licences mises à jour pour client ${clientId}`);
  } catch (error) {
    console.error('❌ Erreur mise à jour licences:', error);
    throw error;
  }
}

/**
 * Crée un enregistrement de facturation
 */
async function createBillingRecord(clientId, plan, session) {
  try {
    const billingData = {
      client_id: clientId,
      plan: plan,
      amount: session.amount_total,
      currency: session.currency,
      stripe_session_id: session.id,
      stripe_customer_id: session.customer,
      stripe_subscription_id: session.subscription,
      payment_date: new Date(),
      status: 'paid'
    };
    
    console.log(`💰 Création enregistrement facturation:`, billingData);
    
    // Exemple d'implémentation :
    // await billingService.createBillingRecord(billingData);
    
    console.log(`✅ Enregistrement facturation créé pour client ${clientId}`);
  } catch (error) {
    console.error('❌ Erreur création facturation:', error);
    throw error;
  }
}

/**
 * Envoie un email de confirmation
 */
async function sendPaymentConfirmation(clientId, plan, session) {
  try {
    const emailData = {
      to: session.customer_details.email,
      client_id: clientId,
      plan: plan,
      amount: session.amount_total / 100,
      currency: session.currency.toUpperCase()
    };
    
    console.log(`📧 Envoi email confirmation:`, emailData);
    
    // Exemple d'implémentation :
    // await emailService.sendPaymentConfirmation(emailData);
    
    console.log(`✅ Email confirmation envoyé à ${emailData.to}`);
  } catch (error) {
    console.error('❌ Erreur envoi email:', error);
    throw error;
  }
}

/**
 * Retourne les fonctionnalités selon le plan
 */
function getPlanFeatures(plan) {
  const features = {
    'SOLO': ['basic_features', 'email_support'],
    'AGENCY': ['basic_features', 'advanced_features', 'priority_support', 'analytics'],
    'TEAM': ['basic_features', 'advanced_features', 'team_management', 'priority_support', 'analytics'],
    'ENTREPRISE': ['all_features', 'dedicated_support', 'custom_integrations', 'analytics', 'api_access']
  };
  
  return features[plan] || [];
}

/**
 * Retourne le nombre de licences selon le plan
 */
function getPlanLicenses(plan) {
  const licenses = {
    'SOLO': 1,
    'AGENCY': 5,
    'TEAM': 10,
    'ENTREPRISE': 50
  };
  
  return licenses[plan] || 1;
}

module.exports = {
  updateClientSubscription,
  updateClientPlan,
  activateClientFeatures,
  updateClientLicenses,
  createBillingRecord,
  sendPaymentConfirmation,
  getPlanFeatures,
  getPlanLicenses
};
