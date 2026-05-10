var express = require('express');
var router = express.Router();
const contactService = require('../services/contact-service');
const clientService = require('../services/client-service');
const xlsx2json = require('xlsx2json');
var libphonenumber=require('libphonenumber-js');
const contactFields = require('../models/contact_fields');
const userService = require('../services/user-service');
const sendService = require('../services/send-sms-service');
const apiService = require('../services/api-service');
const campagneService = require('../services/campagne-service');
const teamService = require('../services/team-request-service');
const request_call = require('request-promise-native');
const smsService = require('../services/sms-service');
const CryptService = require('./cryptFile.js');
const serviceCryptInstance = new CryptService();
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
const endpointSecret = process.env.STRIPE_WEBHOOK_SECRET;

router.post('/getCallback_URL_Status_SMS',function(req,res,next)
	{
		// console.log(req.body);
	 //  console.log('calling Api');
	  clientService.getClientcallback_urlStatusSMS(req.body,function(err,result)
	  {
	
		  return res.json({ data: result}); 
	  })

	});
router.post('/getCallback_URLSMS',function(req,res,next)
	{
		//console.log(req.body);
	  //console.log('calling Api from getCallback_URLSMS');
	  clientService.getClientcallback_URLSMS(req.body,function(err,result)
	  {
	
		  return res.json({ data: result}); 
	  })

	});
router.post('/verify_setup',function(req,res,next)
	{
	
	let  postData=JSON.parse(serviceCryptInstance.decryptData(req.body.body));
    if(typeof(postData)=="string"){
       postData=JSON.parse(postData);
    }
	  clientService.verify_setup(postData,function(err,result)
	  {
	
		  return res.json({ data:serviceCryptInstance.encryptData(result) }); 
	  })

	});
router.post('/extend_period', function (req, res, next) {
    let postData;

    if (req.body.hasOwnProperty('data')) {
        // Si req.body a la propriété 'data', on la décrypte et parse
        try {
            postData = JSON.parse(serviceCryptInstance.decryptData(req.body.data));
            if (typeof postData === "string") {
                postData = JSON.parse(postData);
                   clientService.extend_trial_period(postData, function (err, data) {
        if (err) {
            return res.status(500).json({ error: 'Server error.' });
        }

        return res.json({ data: serviceCryptInstance.encryptData(data) });
    });
            }
        } catch (err) {
            return res.status(400).json({ error: 'Invalid encrypted data format.' });
        }
    } else {
        // Sinon on utilise directement req.body
        postData = req.body;
           clientService.extend_trial_period(postData, function (err, data) {
        if (err) {
            return res.status(500).json({ error: 'Server error.' });
        }

        return res.json({ data: data });
    });
    }

 
});

/*router.post('/extend_period', function (req, res, next) {
	//console.log(req.body)
	let  postData=JSON.parse(serviceCryptInstance.decryptData(req.body.data));
    if(typeof(postData)=="string"){
       postData=JSON.parse(postData);
    }
	clientService.extend_trial_period(postData,function (err,data) {
	 	  return res.json({  data:serviceCryptInstance.encryptData(data)});
	    });
 });*/
router.post('/getCallback_URLTracking',function(req,res,next){
      //console.log(req.body);
	  //console.log('calling Api');
	  clientService.getClientcallback_urltracking(req.body,function(err,result)
	  {	
		  return res.json({ data: result}); 
	  })
	});
router.post('/getCallback_URLAppel',function(req,res,next)
	{
		//console.log(req.body);
	  //console.log('calling Api');
	  clientService.getClientcallback_URLappEnter(req.body,function(err,result)
	  {
	
		  return res.json({ data: result}); 
	  })

	});
  router.post('/addContact',function(req,res,next)
	{
		
	 // console.log('calling Api');
	   var demande=req.body;
  	  contactService.addContactCrm(req,function(err,result)
	  {
	  //   console.log('**********received result***************')
		 // console.log(result);
		 // console.timeEnd("dbsave")
		res.json({ data: 'done'}); 
	  })



	});
   router.post('/addContactApi',function(req,res,next)
	{
		
	 // console.log('calling Api');
	   var demande=req.body;
  	  contactService.addContact(demande,function(err,result)
	  {
	   
		res.json({ data: result}); 
	  })



	});
    router.post('/addContactSolo',function(req,res,next)
	{
		
	console.log('calling Api');
	   var demande=req.body;
    console.log("demande****************",demande)
//setTimeout(function() {
  	  contactService.addContact(demande,function(err,result)
	  {
	  

		// return res.status(200).send('done');
		//res.json({ data: 'done'});
		  return res.json({ data: result}); 
	  })



	});
    router.post('/addQualification',function(req,res,next)
	{
		
	 // console.log('calling Api addQualification');
	   var demande=req.body;
	  
	   clientService.addQualification(demande,function(err,result)
	  {
	  //  console.log('**********received result***************')
	///	 console.log(result);
		  return res.json({ data: result}); 
	  })

	});
  router.post('/addClient',function(req,res,next)
	{
	 // console.log(req.body);
	  clientService.addClient(req.body,function(err,result)
	  {

		  return res.json({ data: result}); 
	  })

	});
    router.post('/updateClient',function(req,res,next)
	{
	
	  clientService.updateClient(req.body,function(err,result)
	  {
		 //console.log(result);
		  return res.json({ data: result}); 
	  })

	});
	    router.post('/activateAccount',function(req,res,next)
	{
	
	  clientService.activeAccountClient(req.body,function(err,result)
	  {
		 //console.log(result);
		  return res.json({ data: result}); 
	  })

	});

router.post('/updateUserApi',function(req,res,next)
	{
	
	  userService.updateUserApi(req.body,function(err,result)
	  {
		 //console.log(result);
		  return res.json({ data: result}); 
	  })

	});
 router.post('/deleteContact', function (req, res, next) {
//  	console.log('calling Api');
// console.log(req.body);
// 	  console.log('**********')
contactService.removeContact(req.body,function (err,data) {

     return res.json({ data: data}); 
    }); 
}); 
router.post('/addUser', function (req, res, next) {
	//console.log(req.body);
 userService.addUser(req.body,function (err,data) {
 	  return res.json({ data: data});
    });    
});
router.post('/addcontactWooc', function (req, res, next) {
	//console.log("addContactWooc")
	contactService.add_contact_wooc(req.body,function(err,rep){
		// console.log(rep)
	return res.json({ data: rep});	
	})
	

});
router.post('/deletecontactWooc', function (req, res, next) {
	//console.log("deletecontactWooc",req.body)
	contactService.delete_contact_wooc(req.body,function(err,rep){
		//console.log(rep)
	return res.json({ data: rep});	
	})
});

router.post('/SendSmsApi',function(req,res,next)
	{
		
	 sendService.sendSmsApi(req.body, function(err, data) {
	 	
		//console.log("emitttttingg");
req.io.emit('new-sms-sortant',{elem:data.all});
//console.log(data);
if(data.hasOwnProperty('data')){
	try{
		var resp=JSON.parse(data.data);
	 return res.send(resp);
	}catch(err){

	 return res.send(data.data);	
	}
	
	}else{
		 return res.json({ data: data});
	}
                 
                });

	});
router.post('/deleteContact', function (req, res, next) {

contactService.removeContact(req.body,function (err,data) {


     return res.json({ data: data}); 
    }); 
});

router.post('/getAccessKey', function (req, res, next) {
	console.log("req.body******",req.body)
userService.getACCESSKEY(req.body,function (err,data) {
 return res.json({ data: data}); 
    }); 
});
router.post('/getZapierAccessKey', function (req, res, next) { 
	//console.log("getAccessKey",req.body)
userService.verifKey(req.body,function (err,data) {
  if(data.hasOwnProperty('compte_inactif')){
  	res.sendStatus(401);
  }else{
  	return res.json({ data: data}); 
  }  
    });

});

router.post('/getAccessKeySolo', function (req, res, next) { 
	//console.log("getAccessKey",req.body)
userService.verifKeyForSolo(req.body,function (err,data) {
	 if(data.hasOwnProperty('go')&&(data.go==true)){
       //return res.json({ data: data.resultt});
      /* console.log("sended*********");
       console.log(data) */
       var obj={};
       obj.key=data.access;
       obj.email=data.email;
      var buf = Buffer.from(JSON.stringify(obj));
     // console.log(buf)
       request_call.post({
    headers: {'content-type' : 'application/json'},
    url:     'https://www.ardary-sms.com/integrations/marketing/add_api_generation.php',
    body:    buf
  }, function(error, response, body){
  	  delete data.email;
  	  /*console.log("body")
  	  console.log(body)*/
    return res.json({data:data});
  });
      }else{
        return res.json({data:data});
      }
   //return res.json({ data: data}); 
    });

});
router.post('/getZapierClient', function (req, res, next) {
clientService.getClientDetailsByKeyForZap(req.body,function (err,data) {
 //console.log("data client*********",data)
  	return res.send(data);
    
    }); 
});
router.post('/twilioSendingSms', function (req, res, next) {

sendService.sendSmsTwilio(req.body,function (err,data) {


     return res.json({ data: data}); 
    }); 
});

router.post('/credentials', function (req, res, next) {

apiService.checkCredentials(req.body,function (err,data) {

	return res.send(data); 
    // return res.json({ data: data}); 
    }); 
});

router.post('/send', function (req, res, next) {
//console.log(req.body);
apiService.sendSmsByzap(req.body,function (err,data) {
//console.log("going to return data");
//console.log(JSON.parse(data)[0]);
var toreturn={};
if(data.hasOwnProperty('data')){
	//console.log(JSON.parse(data.data))
toreturn=JSON.parse(data.data)[0]
	 return res.send(toreturn);
	}else{
		 return res.send(data);
	}
/*toreturn.id=JSON.parse(data)[0].id;
toreturn.date_add=JSON.parse(data)[0].date_add;
return res.send(toreturn);*/  
    }); 
});
router.post('/refund', function (req, res, next) {

apiService.checkBalance(req.body,function (err,data) {

	return res.send(data); 
    // return res.json({ data: data}); 
    }); 
});
router.post('/activateSocket', function (req, res, next) {
console.log("activateSocket*****",req.body)
	
	let  postData=JSON.parse(serviceCryptInstance.decryptData(req.body.data));
    if(typeof(postData)=="string"){
       postData=JSON.parse(postData);
    }
    console.log("postData****",postData)
apiService.activateSocket(postData,function (err,data) {

	return res.send(data); 
    // return res.json({ data: data}); 
    }); 
});

router.post('/addCampaignSolo', function (req, res, next) {
campagneService.addCampagneSolo(req.body,function (err,data) {
// console.log("reponse envoyé",data)
 	  return res.json({ data: data});
    });
});
router.post('/addShopToClient', function (req, res, next) {
	console.log("addShopToClient******",req.body)
clientService.addNewShopToCrmInfo(req.body,function (err,data) {
 	  return res.json({ data: data});
    });
});
router.post('/getShopByClient', function (req, res, next) {
clientService.getShop(req.body,function (err,data) {
 	  return res.json({ data: data});
    });
});
router.post('/setClientInfos', function (req, res, next) {
clientService.setInfosClient(req.body,function (err,data) {
 	  return res.json({ data: data});
    });
});
router.post('/getClientTeam', function (req, res, next) {
	console.log( 'getClientTeam :   ', req.body)
clientService.getClientTeam(req.body,function (err,data) {
 	  return res.json({ data: data});
    });
});

router.post('/getAbonnementDetails', function (req, res, next) {
clientService.getAbonnementDetails(req.body,function (err,data) {
 	  return res.json({ data: data});
    });
});
router.post('/updateStatus', function (req, res, next) {
	//console.log(req.body)
teamService.updateStatusRequest(req.body,function (err,data) {
 	  return res.json({ data: data});
    });
});

router.post('/leftTeam', function (req, res, next) {
//	console.log(req.body)
teamService.leftTeamRequest(req.body,function (err,data) {
 	  return res.json({ data: data});
    });
});
router.get('/getSyncAccount', function (req, res, next) {
	//console.log(req.body)
clientService.getSyncAccount(function (err,data) {
 	  return res.json({ data: data});
    });
});
router.post('/addParam', function (req, res, next) {
// console.log("addparam*****",req.body)
clientService.addParam(req.body,function (err,data) {
 	  return res.json(data);
    });
});
router.post('/importationFinished', function (req, res, next) {

 	console.log("*****************importationFinished***************")
 console.log(req.body);

contactService.updateImportedDataField(req.body, function(err, rep) {
  var tosend={};
                
                 var demande=req.body;
                 demande=demande.data
                  tosend.id_client=demande.header.id_client;
                 tosend.title='importation-crm-finished';
                
                 tosend.AccessKey=demande.header.crm_access_key;
                 tosend.crm_name=demande.header.crm_name;
                  tosend.email=demande.header.crm_login;
                 //  console.log("to send*************")
                 // console.log(tosend)
                  //sended.io.emit('new-sms-sortant',{elem:57864821});
                   req.io.emit('importation-crm-finished',tosend);
	return res.send(rep); 
    // return res.json({ data: data}); 
    }); 
});
router.post('/getCallsToQualify', function(req, res, next) {
    smsService.getCalls_Not_Qualify(req.body, function(err, data) {
        // console.log(data); 
        return res.json({
            data: data
        });
    });
});
// 🔹 Mapping entre les plans et les liens Stripe (test) - Support mensuel/annuel
const stripeLinks = {
  'SOLO': {
    monthly: 'https://buy.stripe.com/test_9B66oH5X68bIf3Z9Jv7EQ00', // 🔸 Lien mensuel SOLO
    yearly: 'https://buy.stripe.com/test_SOLO_YEARLY...' // 🔸 Lien annuel SOLO
  },
  'AGENCY': {
    monthly: 'https://buy.stripe.com/test_aFa5kD2KU4ZwdZV4pb7EQ01', // 🔸 Lien mensuel AGENCY
    yearly: 'https://buy.stripe.com/test_AGENCY_YEARLY...' // 🔸 Lien annuel AGENCY
  },
  'TEAM': {
    monthly: 'https://buy.stripe.com/test_cNi14nbhqajQdZV5tf7EQ02', // 🔸 Lien mensuel TEAM
    yearly: 'https://buy.stripe.com/test_TEAM_YEARLY...' // 🔸 Lien annuel TEAM
  },
  'ENTREPRISE': {
    monthly: 'https://buy.stripe.com/test_8x25kD4T2crY6xtcVH7EQ03', // 🔸 Lien mensuel ENTREPRISE
    yearly: 'https://buy.stripe.com/test_ENTREPRISE_YEARLY...' // 🔸 Lien annuel ENTREPRISE
  }
};

// 🔹 Fonction pour créer un lien de paiement avec métadonnées
async function createPaymentLinkWithMetadata(plan, clientId) {
  try {
    const priceId = getPriceIdForPlan(plan);
    if (!priceId) {
      throw new Error(`Plan ${plan} non trouvé`);
    }

    const paymentLink = await stripe.paymentLinks.create({
      line_items: [{
        price: priceId,
        quantity: 1,
      }],
      metadata: {
        client_id: clientId,
        plan: plan,
        // 🔸 Ajoutez d'autres métadonnées ici
        user_email: req.query.email || 'unknown',
        user_name: req.query.name || 'unknown',
        campaign_id: req.query.campaign_id || '',
        source: req.query.source || 'web'
      },
      after_completion: {
        type: 'redirect',
        redirect: {
          url: `https://votre-domaine.com/payment-success?client_id=${clientId}&plan=${plan}`
        }
      }
    });

    return paymentLink.url;
  } catch (error) {
    console.error('Erreur création lien paiement:', error);
    throw error;
  }
}

// 🔹 Mapping des prix Stripe (CONFIGUREZ AVEC VOS VRAIS price_id)
// ⚠️  IMPORTANT: Utilisez price_id, PAS product_id !
function getPriceIdForPlan(plan, isYearly = false) {
  const priceMapping = {
    'SOLO': {
      monthly: 'price_1SI5qFGgdutbOrmPDDloPcBZ', // 🔸 Votre vrai price_id SOLO mensuel
      yearly: 'price_1SOLO_YEARLY...' // 🔸 Votre vrai price_id SOLO annuel
    },
    'AGENCY': {
      monthly: 'price_1AGENCY_MONTHLY...', // 🔸 Votre vrai price_id AGENCY mensuel
      yearly: 'price_1AGENCY_YEARLY...' // 🔸 Votre vrai price_id AGENCY annuel
    },
    'TEAM': {
      monthly: 'price_1TEAM_MONTHLY...', // 🔸 Votre vrai price_id TEAM mensuel
      yearly: 'price_1TEAM_YEARLY...' // 🔸 Votre vrai price_id TEAM annuel
    },
    'ENTREPRISE': {
      monthly: 'price_1ENTREPRISE_MONTHLY...', // 🔸 Votre vrai price_id ENTREPRISE mensuel
      yearly: 'price_1ENTREPRISE_YEARLY...' // 🔸 Votre vrai price_id ENTREPRISE annuel
    }
  };
  
  const planPrices = priceMapping[plan];
  if (!planPrices) return null;
  
  return isYearly ? planPrices.yearly : planPrices.monthly;
}

// 🔹 Fonction pour récupérer les price_id depuis un product_id
async function getPriceIdsFromProduct(productId) {
  try {
    const prices = await stripe.prices.list({
      product: productId,
      active: true
    });
    return prices.data;
  } catch (error) {
    console.error('Erreur récupération prix:', error);
    return [];
  }
}

// 🔹 Fonction pour traiter un paiement réussi
async function processSuccessfulPayment(clientId, plan, session) {
  console.log(`🎉 Traitement paiement réussi pour client ${clientId}, plan ${plan}`);
  
  // 🔸 Exemples d'actions à effectuer :
  
  // 1. Activer le compte client
  // await clientService.activateAccount({ client_id: clientId, plan: plan });
  
  // 2. Envoyer un email de confirmation
  // await sendConfirmationEmail(clientId, plan, session);
  
  // 3. Mettre à jour la base de données
  // await updateClientSubscription(clientId, plan, session.id);
  
  // 4. Notifier l'équipe
  // await notifyTeam(clientId, plan);
  
  console.log(`✅ Paiement traité avec succès pour ${clientId}`);
}

// 🔹 Solution 2: Stockage temporaire client_id dans une Map (plus simple)
// Note: Le stockage est maintenant dans server.js pour être partagé

// 🔹 Endpoint pour créer un lien avec stockage temporaire
router.get("/create-payment-link-simple", (req, res) => {
  const { plan, client_id } = req.query;

  if (!plan || !client_id) {
    return res.status(400).send("Paramètres manquants");
  }

  const link = stripeLinks[plan.toUpperCase()];
  if (!link) {
    return res.status(400).send("Plan inconnu");
  }

  // 🔸 Stocker temporairement l'association
  const paymentId = `${Date.now()}_${client_id}`;
  pendingPayments.set(paymentId, { client_id, plan });
  
  // 🔸 Ajouter l'ID de paiement à l'URL de redirection
  const linkWithParams = `${link}?client_reference_id=${paymentId}`;
  
  console.log(`🧾 Client ${client_id} a choisi le plan ${plan} (ID: ${paymentId})`);
  res.redirect(linkWithParams);
});

// 🔹 Endpoint qui redirige vers le lien Stripe
router.get("/create-payment-link", async (req, res) => {
  const { plan, client_id, isYearly } = req.query;

  if (!plan || !client_id) {
    return res.status(400).send("Paramètres manquants");
  }

  // 🔸 Convertir isYearly en boolean
  const isYearlyBoolean = isYearly === 'true';

  try {
    // 🔸 Solution temporaire : Utiliser les liens statiques avec client_reference_id
    const planLinks = stripeLinks[plan.toUpperCase()];
    if (!planLinks) {
      throw new Error(`Plan ${plan} non trouvé`);
    }
    
    // 🔸 Sélectionner le bon lien selon le type de facturation
    const staticLink = isYearlyBoolean ? planLinks.yearly : planLinks.monthly;
    if (!staticLink) {
      throw new Error(`Lien ${isYearlyBoolean ? 'annuel' : 'mensuel'} non trouvé pour le plan ${plan}`);
    }

    // 🔸 Stocker temporairement l'association client_id + plan + autres champs
    const paymentId = `${Date.now()}_${client_id}`;
    
    // 🔸 Utiliser le stockage partagé avec plus de données
    const { pendingPayments } = require('../shared-storage');
    pendingPayments.set(paymentId, { 
      client_id, 
      plan: plan.toUpperCase(),
      isYearly: isYearlyBoolean, // 🔸 Ajouter le type de facturation
      // 🔸 Ajoutez d'autres champs ici
      user_email: req.query.email || 'unknown',
      user_name: req.query.name || 'unknown',
      campaign_id: req.query.campaign_id || null,
      source: req.query.source || 'web'
    });
    
    // 🔸 Ajouter l'ID de paiement à l'URL de redirection
    const linkWithParams = `${staticLink}?client_reference_id=${paymentId}`;
    
    console.log(`🧾 Client ${client_id} a choisi le plan ${plan} (${isYearlyBoolean ? 'annuel' : 'mensuel'}) - client_reference_id: ${paymentId}`);
    return res.redirect(linkWithParams);

  } catch (error) {
    console.error('Erreur création lien paiement:', error);
    return res.status(500).send("Erreur lors de la création du lien de paiement");
  }
});
// ✅ WEBHOOK HANDLER REMOVED - Must be implemented in main Express app
// See instructions below for proper implementation

module.exports = router; 
