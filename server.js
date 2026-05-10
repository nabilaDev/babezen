#!/usr/bin/env node

/**
 * Module dependencies.
 */

var io = require('socket.io')(server);
var ios = require('socket.io-express-session');

//var app = require('../app');
var fs = require('fs');
var debug = require('debug')('workspace:server');
var https = require('https');
// var hskey = fs.readFileSync('./mykey.key', 'utf8');
// var hscert = fs.readFileSync('./mycert.crt' ,'utf8');


const createError = require('http-errors');
const express = require('express');
const path = require('path');
var dir_mykey = path.join(__dirname,'../../certif/mykey.key');
var dir_mycert = path.join(__dirname,'../../certif/mycert.crt');
console.log('dir_mykey  ',dir_mykey);
try {
var hskey = fs.readFileSync(dir_mykey, 'utf8');
var hscert = fs.readFileSync(dir_mycert ,'utf8');
} catch (err) {
  console.error('Erreur lors de la lecture des fichiers :', err);
}
//console.log('hskey  ',hskey);
var credentials = {
    key: hskey,
    cert: hscert
};
const cookieParser = require('cookie-parser');
const logger = require('morgan');
const bodyParser = require('body-parser');
const cors = require('cors');
const busboy = require('connect-busboy');
const flash = require('connect-flash');
const expressSession = require('express-session');
const MemoryStore = require('memorystore')(expressSession)

// ✅ Import Stripe pour le webhook
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
const endpointSecret = process.env.STRIPE_WEBHOOK_SECRET;

// ✅ Stockage partagé pour les paiements en attente
const { pendingPayments } = require('../shared-storage');

// ✅ Import du gestionnaire de paiements
const { updateClientSubscription } = require('./payment-handler');

const app = express();

// ✅ WEBHOOK STRIPE - DOIT être AVANT bodyParser.json()
app.post('/webhook', express.raw({ type: 'application/json' }), async (req, res) => {
  const signature = req.headers['stripe-signature'];
  let event;
  
  try {
    event = stripe.webhooks.constructEvent(req.body, signature, endpointSecret);
    console.log("✅ Webhook signature verified successfully");
  } catch (err) {
    console.log("⚠️  Webhook signature verification failed:", err.message);
    return res.sendStatus(400);
  }

  // ✅ Traitement des événements Stripe
  switch (event.type) {
    case 'checkout.session.completed':
      const session = event.data.object;
      console.log("session*****", session);
      
      // 🔸 Récupération via client_reference_id (solution temporaire)
      let clientId = "unknown";
      let plan = "unknown";
      
      if (session.client_reference_id) {
        // Récupération depuis le stockage local
        const paymentData = pendingPayments.get(session.client_reference_id);
        if (paymentData) {
          clientId = paymentData.client_id;
          plan = paymentData.plan;
          const isYearly = paymentData.isYearly || false;
          // 🔸 Récupérer les autres champs
          const userEmail = paymentData.user_email || 'unknown';
          const userName = paymentData.user_name || 'unknown';
          const campaignId = paymentData.campaign_id || null;
          const source = paymentData.source || 'web';
          
          // Nettoyer le stockage temporaire
          pendingPayments.delete(session.client_reference_id);
          console.log(`🔍 Données récupérées: client_id=${clientId}, plan=${plan}, isYearly=${isYearly}, email=${userEmail}, name=${userName}, campaign=${campaignId}, source=${source}`);
        } else {
          console.log(`⚠️  Aucune donnée trouvée pour client_reference_id: ${session.client_reference_id}`);
        }
      }
      
      // 🔸 Fallback sur les métadonnées si disponibles
      if (clientId === "unknown" && session.metadata) {
        clientId = session.metadata.client_id || "unknown";
        plan = session.metadata.plan || "unknown";
      }
      
      console.log(`✅ Paiement réussi pour le client ${clientId} - Plan: ${plan}`);
      console.log(`💰 Montant: ${session.amount_total / 100} ${session.currency.toUpperCase()}`);
      console.log(`👤 Email client: ${session.customer_details.email}`);
      
      // 🔸 Traitement du paiement réussi - MISE À JOUR BASE DE DONNÉES
      try {
        console.log(`Traitement du paiement pour client ${clientId}, plan ${plan}`);
        
        // 🔸 MISE À JOUR BASE DE DONNÉES ICI
        await updateClientSubscription(clientId, plan, session);
        
      } catch (error) {
        console.error('Erreur traitement paiement:', error);
      }
      break;

    case 'invoice.paid':
      const invoice = event.data.object;
      console.log(`✅ Facture payée: ${invoice.id} - Montant: ${invoice.amount_paid / 100} ${invoice.currency.toUpperCase()}`);
      break;

    case 'invoice.payment_succeeded':
      const invoicePayment = event.data.object;
      console.log(`✅ Paiement de facture réussi: ${invoicePayment.id}`);
      break;

    case 'customer.subscription.created':
      const subscription = event.data.object;
      console.log(`🔄 Nouvel abonnement créé: ${subscription.id}`);
      break;

    case 'customer.subscription.updated':
      const updatedSubscription = event.data.object;
      console.log(`🔄 Abonnement mis à jour: ${updatedSubscription.id}`);
      break;

    case 'payment_intent.succeeded':
      const paymentIntent = event.data.object;
      console.log(`💳 PaymentIntent réussi: ${paymentIntent.amount} ${paymentIntent.currency.toUpperCase()}`);
      break;

    default:
      console.log(`📋 Événement non géré: ${event.type}`);
  }

  res.sendStatus(200);
});

// ✅ MAINTENANT on peut ajouter bodyParser pour les autres routes
// app.use(bodyParser.json());
//app.use(bodyParser.urlencoded({ extended: false }));
app.use( bodyParser.json({limit: '50mb'}) );
app.use(bodyParser.urlencoded({
  limit: '50mb',
  extended: true,
  parameterLimit:50000
}))

const autocompleteRouter=require('../routes/autocomplete');
const autocompleteListRouter=require('../routes/autocompleteListe');
const indexRouter = require('../routes/index');
const usersRouter = require('../routes/users');
const hcodeStatsRouter = require('../routes/hcode_stat');
const smsRouter = require('../routes/sms');
const smsTypeRouter = require('../routes/smstype');
const listeRouter = require('../routes/list');
const contactRouter = require('../routes/contact');
const sendRouter = require('../routes/sendSMS');
const contactListeRouter = require('../routes/contact_list');
const contactFieldRouter = require('../routes/contact_field');
//const restApi = require('./routes/Client_Rest');
//const signatureRouter = require('./routes/signature');
const clientRouter = require('../routes/client');
const campagneRouter = require('../routes/campagne');
const db = require('../models/connexion');
const uploadRouter = require('../routes/uploadFile');
const list = require('../routes/list');
const stat_connexion = require('../routes/stat_connexion');
var i18n =require('../i18n/i18n') ;
const passport = require('passport');
const apiRouter = require('../routes/api');
const contratRouter = require('../routes/contrat');
const uploadSignRouter= require('../routes/uploadSignFile');
const signatureRouter = require('../routes/signature');
const factureRouter = require('../routes/facture'); 
const appelRouter = require('../routes/appel_video');
const ticketRouter = require('../routes/ticket');
const teamRouter = require('../routes/teamRequest');
const segmentRouter = require('../routes/segment');
const campagneAppelRouter = require('../routes/campagneAppel');
const shopsRouter = require('../routes/shops');
const crmRouter = require('../routes/crm');
const uploadFileGooGleStorageRouter=require('../routes/uploadFileGooGleStorage');
require('../auth/passeport')(passport); // pass passport for configuration



app.use(cors());
app.use((req, res, next) => {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader(
    "Access-Control-Allow-Methods",
    "OPTIONS, GET, POST, PUT, PATCH, DELETE"
  );
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
  next();
});
// view engine setup
app.set('views', '/home/ardarysms/public_html/optimisation/angularV0/ardary-backend_solo/views');
app.set('view engine', 'jade');
app.use(logger('dev'));

app.use(cookieParser());
app.use(express.static(path.join('../'+__dirname, 'public')));
app.use(busboy());
app.use(flash());

var configuredSession = expressSession({
  secret: 'xxxxxxx',
  saveUninitialized: true,
  resave: true

});
app.configuredSession = configuredSession;
app.use(configuredSession);
app.use(passport.initialize());
app.use(passport.session());

/*app.use('/rest', restApi);*/

//app.use('/signature',signatureRouter);

//const Account = require('./models/user');
// passport config
//passport.use(new LocalStrategy(Account.authenticate()));
//passport.serializeUser(Account.serializeUser());
//mapping entre id user et session
//passport.deserializeUser(Account.deserializeUser());
// catch 404 and forward to error handler

 // and user description to pass into our socket session





var port = normalizePort(process.env.PORT || '3008');







app.set('port', port);


/**
 * Create HTTP server.
 */

var server = https.createServer(credentials,app);

/**
 * Listen on provided port, on all network interfaces.
 */






server.listen(port);

/******************/

//configure socket.io to use express session
//io.use(ios(app.configuredSession,{autoSave:true}));
/*////////////////*/
server.io = require('socket.io').listen(server);
server.io.use(ios(app.configuredSession, {autoSave: true}));
require('../socket-io')(server);
app.use(function(req,res,next){
    req.io = server.io;
    next();
});

// expose io globally via shared storage for emitters (after it's initialized)
const { setIo } = require('../shared-storage');
setIo(server.io);
app.use('/autocomplete', autocompleteRouter);
app.use('/autocompleteListe', autocompleteListRouter);
app.use('/api', apiRouter);
app.use('/', indexRouter);
app.use('/users', usersRouter);
app.use('/sms', smsRouter); 
app.use('/file', uploadRouter);
app.use('/list',list);
app.use('/statConnexion',stat_connexion);
app.use('/smsType',smsTypeRouter);
app.use('/contact',contactRouter);
app.use('/liste', listeRouter); 
app.use('/contact_field', contactFieldRouter);

app.use('/sendSMS', sendRouter);
app.use('/hcode_stat', hcodeStatsRouter);
app.use('/campagne', campagneRouter);
app.use('/contactlist', contactListeRouter);
app.use('/statConnexion',stat_connexion);
app.use('/client',clientRouter);
app.use('/signature',signatureRouter);
app.use('/file_Signature', uploadSignRouter);
app.use('/contrat',contratRouter);
app.use('/facture',factureRouter); 
app.use('/appel',appelRouter);
app.use('/ticket',ticketRouter);
app.use('/team',teamRouter);
app.use('/segment',segmentRouter);
app.use('/campagneAppel',campagneAppelRouter);
app.use('/crm',crmRouter);
app.use('/fileGS',uploadFileGooGleStorageRouter);
server.on('error', onError);
server.on('listening', onListening);




/**
 * Normalize a port into a number, string, or false.
 */
// catch 404 and forward to error handler
app.use(function (req, res, next) {
  next(createError(404));
});

// error handler
app.use(function (err, req, res, next) {
  // set locals, only providing error in development
  res.locals.message = err.message;
  res.locals.error = req.app.get('env') === 'development' ? err : {};

  // render the error page
  res.status(err.status || 500);
  res.render('error');
});


function normalizePort(val) {
  var port = parseInt(val, 10);

  if (isNaN(port)) {
    // named pipe
    return val;
  }

  if (port >= 0) {
    // port number
    return port;
  }

  return false;
}

/**
 * Event listener for HTTP server "error" event.
 */

function onError(error) {
  if (error.syscall !== 'listen') {
    throw error;
  }

  var bind = typeof port === 'string'
    ? 'Pipe ' + port
    : 'Port ' + port;

  // handle specific listen errors with friendly messages
  switch (error.code) {
    case 'EACCES':
      console.error(bind + ' requires elevated privileges');
      process.exit(1);
      break;
    case 'EADDRINUSE':
      console.error(bind + ' is already in use');
      process.exit(1);
      break;
    default:
      throw error;
  }
}

/**
 * Event listener for HTTP server "listening" event.
 */

function onListening() {
  var addr = server.address();
  var bind = typeof addr === 'string'
    ? 'pipe ' + addr
    : 'port ' + addr.port;
  debug('Listening on ' + bind);
}

// ✅ Le stockage partagé est maintenant dans shared-storage.js
// ✅ Les fonctions de gestion des paiements sont dans payment-handler.js

