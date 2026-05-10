# 🚀 Guide d'intégration Stripe - Passage de l'ID client au webhook

## 📋 Problème résolu
Passer l'ID client au webhook Stripe sans installer de modules supplémentaires dans le frontend, en utilisant les liens de paiement Stripe.

## 🔧 Solutions implémentées

### **Solution 1 : Métadonnées Stripe (Recommandée)**

#### ✅ Avantages
- Métadonnées stockées directement dans Stripe
- Pas de stockage temporaire nécessaire
- Plus robuste et fiable
- Compatible avec tous les types de liens Stripe

#### 🔧 Configuration requise
1. **Configurer les price_id dans votre dashboard Stripe**
2. **Mettre à jour le mapping des prix** dans `api.js` :

```javascript
function getPriceIdForPlan(plan) {
  const priceMapping = {
    'SOLO': 'price_1234567890', // Remplacez par vos vrais price_id
    'AGENCY': 'price_1234567891',
    'TEAM': 'price_1234567892',
    'ENTREPRISE': 'price_1234567893'
  };
  return priceMapping[plan];
}
```

#### 🚀 Utilisation
```javascript
// Frontend - reste identique
window.open(`${apiUrl}/api/create-payment-link?plan=${planName}&client_id=${clientId}`, '_blank');
```

### **Solution 2 : Stockage temporaire (Alternative simple)**

#### ✅ Avantages
- Plus simple à implémenter
- Pas besoin de configurer les price_id
- Fonctionne avec vos liens statiques existants

#### ⚠️ Limitations
- Stockage en mémoire (perdu si redémarrage serveur)
- Moins robuste pour la production

#### 🚀 Utilisation
```javascript
// Frontend - utiliser l'endpoint simple
window.open(`${apiUrl}/api/create-payment-link-simple?plan=${planName}&client_id=${clientId}`, '_blank');
```

## 🔄 Flux de fonctionnement

### Solution 1 (Métadonnées)
1. **Frontend** → Appel à `/create-payment-link?plan=AGENCY&client_id=123`
2. **Backend** → Création d'un lien Stripe avec métadonnées `{client_id: "123", plan: "AGENCY"}`
3. **Stripe** → Redirection vers le lien de paiement
4. **Client** → Paiement sur Stripe
5. **Stripe** → Webhook vers votre backend avec les métadonnées
6. **Backend** → Traitement du paiement avec `client_id` et `plan`

### Solution 2 (Stockage temporaire)
1. **Frontend** → Appel à `/create-payment-link-simple?plan=AGENCY&client_id=123`
2. **Backend** → Stockage temporaire + redirection vers lien statique
3. **Stripe** → Webhook avec `client_reference_id`
4. **Backend** → Récupération des données via `client_reference_id`

## 🛠️ Configuration du webhook

### Endpoint webhook configuré
```javascript
router.post('/webhook', express.raw({ type: 'application/json' }), (req, res) => {
  // Vérification signature
  // Traitement des événements
  // Récupération client_id et plan
  // Traitement du paiement réussi
});
```

### Événements gérés
- `checkout.session.completed` : Paiement réussi
- `payment_intent.succeeded` : Paiement confirmé
- `payment_method.attached` : Méthode de paiement ajoutée

## 🔧 Actions à effectuer après paiement

### Dans `processSuccessfulPayment()`
```javascript
async function processSuccessfulPayment(clientId, plan, session) {
  // 1. Activer le compte client
  await clientService.activateAccount({ client_id: clientId, plan: plan });
  
  // 2. Envoyer email de confirmation
  await sendConfirmationEmail(clientId, plan, session);
  
  // 3. Mettre à jour la base de données
  await updateClientSubscription(clientId, plan, session.id);
  
  // 4. Notifier l'équipe
  await notifyTeam(clientId, plan);
}
```

## 🧪 Test de l'intégration

### 1. Test avec Stripe CLI
```bash
stripe listen --forward-to localhost:3008/api/webhook
```

### 2. Test des liens de paiement
```bash
# Test solution 1
curl "http://localhost:3008/api/create-payment-link?plan=AGENCY&client_id=123"

# Test solution 2
curl "http://localhost:3008/api/create-payment-link-simple?plan=AGENCY&client_id=123"
```

### 3. Vérification des logs
```javascript
console.log(`✅ Paiement réussi pour le client ${clientId} - Plan: ${plan}`);
```

## 🔒 Sécurité

### Vérification des webhooks
- Signature Stripe vérifiée avec `endpointSecret`
- Gestion des erreurs de signature
- Validation des données reçues

### Gestion des erreurs
- Logs détaillés pour le debugging
- Gestion des paiements échoués
- Nettoyage du stockage temporaire

## 📝 Notes importantes

1. **Remplacez les price_id** par vos vrais identifiants Stripe
2. **Configurez l'endpointSecret** pour la production
3. **Testez avec Stripe CLI** avant le déploiement
4. **Implémentez les actions** dans `processSuccessfulPayment()`
5. **Configurez les URLs de redirection** dans Stripe

## 🚀 Déploiement

1. **Mise à jour des price_id** dans le code
2. **Configuration du webhook** dans le dashboard Stripe
3. **Test en mode test** avec Stripe CLI
4. **Déploiement en production** avec les clés live
