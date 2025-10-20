//-----------------------------------------------------------------------------------
//      ____  ____   ___      _ _____ _____  __        _______ ____
//     |  _ \|  _ \ / _ \    | | ____|_   _| \ \      / / ____| __ )
//     | |_) | |_) | | | |_  | |  _|   | |    \ \ /\ / /|  _| |  _ \
//     |  __/|  _ <| |_| | |_| | |___  | |     \ V  V / | |___| |_) |
//     |_|   |_| \_\\___/ \___/|_____| |_|      \_/\_/  |_____|____/
//
//-----------------------------------------------------------------------------------

//-----------------------------------------------------------------------------------
//     __  __  ___  ___  _   _ _    ___
//    |  \/  |/ _ \|   \| | | | |  | __|
//    | |\/| | (_) | |) | |_| | |__| _|
//    |_|  |_|\___/|___/ \___/|____|___|
//
//-----------------------------------------------------------------------------------
const express = require('express');
const path = require('path');
const app = express();
const port = 3000;

// Middleware pour servir les fichiers statiques
app.use(express.static(path.join(__dirname, 'RESSOURCES')));
app.use(express.static(path.join(__dirname, 'FICHIERS')));

// Route pour l'index
app.get('/', (req, res) => {
    console.log("------------------ INDEX --------------");
    res.sendFile(path.join(__dirname, 'html/menu.html'));
});
// Nouvelle route pour redirection
app.get('/rediriger', (req, res) => {
    console.log("http://82.66.168.61:3838");
    res.redirect('http://82.66.168.61:3838');
});
// Nouvelle route pour redirection
app.get('/rediriger2', (req, res) => {
    console.log("*** Redirecti05 ***");
    res.redirect('http://82.66.168.61:3001');
});
// Nouvelle route pour redirection
app.get('/rediriger3', (req, res) => {
    console.log("*** Redirection vers http://127.0.0.1:5605 ***");
    res.redirect('http://82.66.168.61:4200');
});
app.get('/rediriger4', (req, res) => {
    console.log("*** Redirection vers http://127.0.0.1:5605 ***");
    res.redirect('http://82.66.168.61:3002');
});
// Route pour /acceuil
app.get('/acceuil', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/acceuil.html'));
});
// Route pour /acceuil
app.get('/e_p', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/e_p.html'));
});
// Route pour /acceuil
app.get('/pred', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/pred.html'));
});
// Route pour /acceuil
app.get('/explication', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/explication.html'));
});

app.get('/contexte', (req, res) => {
    console.log("*** /c ***");
    res.sendFile(path.join(__dirname, 'html/contexte.html'));
});
app.get('/conso_Fduree', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/conso_Fduree.html'));
});



app.get('/conso_Fprix', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/conso_Fprix.html'));
});
app.get('/conso_Fpop', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/conso_Fpop.html'));
});

app.get('/prev_DureeJour', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/prev_DureeJour.html'));
});
app.get('/prev_prix', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/prev_prix.html'));
});

app.get('/reg_mult', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/reg_mult.html'));
});
app.get('/contact', (req, res) => {
    console.log("*** /acceuil ***");
    res.sendFile(path.join(__dirname, 'html/contact.html'));
});
// Démarrage du serveur
// Démarrage du serveur
app.listen(port, () => {
    console.log(`Serveur démarré sur http://localhost:${port}`);
});
//-----------------------------------------------------------------------------------
//     _____ ___ _   _
//    |  ___|_ _| \ | |
//    | |_   | ||  \| |
//    |  _|  | || |\  |
//    |_|   |___|_| \_|
//
//-----------------------------------------------------------------------------------
//                                /T /I
//                               / |/ | .-~/
//                           T\ Y  I  |/  /  _
//          /T               | \I  |  I  Y.-~/
//         I l   /I       T\ |  |  l  |  T  /
//      T\ |  \ Y l  /T   | \I  l   \ `  l Y
//  __  | \l   \l  \I l __l  l   \   `  _. |
//  \ ~-l  `\   `\  \  \ ~\  \   `. .-~   |
//   \   ~-. "-.  `  \  ^._ ^. "-.  /  \   |
// .--~-._  ~-  `  _  ~-_.-"-." ._ /._ ." ./
//  >--.  ~-.   ._  ~>-"    "\   7   7   ]
// ^.___~"--._    ~-{  .-~ .  `\ Y . /    |
//  <__ ~"-.  ~       /_/   \   \I  Y   : |
//    ^-.__           ~(_/   \   >;._:   | l______
//        ^--.,___.-~"  /_/   !  `-.~"--l_ /     ~"-.
//               (_/ .  ~(   /'     "~"--,Y   -=b-. _)
//                (_/ .  \  :           / l      c"~o \
//                 \ /    `.    .     .^   \_.-~"~--.  )
//                  (_/ .   `  /     /       !       )/
//                   / / _.   '.   .':      /        '
//                   ~(_/ .   /    _  `  .-<_
//                     /_/ . ' .-~" `.  / \  \          ,z=.
//                     ~( /   '  :   | K   "-.~-.______//
//                       "-,.    l   I/ \_    __{--->;._(==.
//                        //(     \  <    ~"~"     //
//                       /' /\     \  \     ,v=.  ((
//                     .^. / /\     "  }__ //===-  `
//                    / / ' '  "-.,__ {---(==-
//                  .^ '       :  T  ~"   ll
//                 / .  .  . : | :!        \
//                (_/  /   | | j-"          ~^
//                  ~-<_(_.^-~"
//
//-----------------------------------------------------------------------------------
//     ___           _            _     _       _       _   _
//    | _ ) __ _ _ _| |__  ___ __| |___| |_    /_\  _ _| |_| |_  ___ _ _ _  _
//    | _ \/ _` | '_| '_ \/ -_) _` / -_)  _|  / _ \| ' \  _| ' \/ _ \ ' \ || |
//    |___/\__,_|_| |_.__/\___\__,_\___|\__| /_/ \_\_||_\__|_||_\___/_||_\_, |
//                                                                        |__/
//-----------------------------------------------------------------------------------

//-----------------------------------------------------------------------------------
//     _____ ___ _   _
//    |  ___|_ _| \ | |
//    | |_   | ||  \| |
//    |  _|  | || |\  |
//    |_|   |___|_| \_|
//
//-----------------------------------------------------------------------------------
//                                /T /I
//                               / |/ | .-~/
//                           T\ Y  I  |/  /  _
//          /T               | \I  |  I  Y.-~/
//         I l   /I       T\ |  |  l  |  T  /
//      T\ |  \ Y l  /T   | \I  l   \ `  l Y
//  __  | \l   \l  \I l __l  l   \   `  _. |
//  \ ~-l  `\   `\  \  \ ~\  \   `. .-~   |
//   \   ~-. "-.  `  \  ^._ ^. "-.  /  \   |
// .--~-._  ~-  `  _  ~-_.-"-." ._ /._ ." ./
//  >--.  ~-.   ._  ~>-"    "\   7   7   ]
// ^.___~"--._    ~-{  .-~ .  `\ Y . /    |
//  <__ ~"-.  ~       /_/   \   \I  Y   : |
//    ^-.__           ~(_/   \   >;._:   | l______
//        ^--.,___.-~"  /_/   !  `-.~"--l_ /     ~"-.
//               (_/ .  ~(   /'     "~"--,Y   -=b-. _)
//                (_/ .  \  :           / l      c"~o \
//                 \ /    `.    .     .^   \_.-~"~--.  )
//                  (_/ .   `  /     /       !       )/
//                   / / _.   '.   .':      /        '
//                   ~(_/ .   /    _  `  .-<_
//                     /_/ . ' .-~" `.  / \  \          ,z=.
//                     ~( /   '  :   | K   "-.~-.______//
//                       "-,.    l   I/ \_    __{--->;._(==.
//                        //(     \  <    ~"~"     //
//                       /' /\     \  \     ,v=.  ((
//                     .^. / /\     "  }__ //===-  `
//                    / / ' '  "-.,__ {---(==-
//                  .^ '       :  T  ~"   ll
//                 / .  .  . : | :!        \
//                (_/  /   | | j-"          ~^
//                  ~-<_(_.^-~"
//
//-----------------------------------------------------------------------------------
//     ___           _            _     _       _       _   _
//    | _ ) __ _ _ _| |__  ___ __| |___| |_    /_\  _ _| |_| |_  ___ _ _ _  _
//    | _ \/ _` | '_| '_ \/ -_) _` / -_)  _|  / _ \| ' \  _| ' \/ _ \ ' \ || |
//    |___/\__,_|_| |_.__/\___\__,_\___|\__| /_/ \_\_||_\__|_||_\___/_||_\_, |
//                                                                        |__/
//-----------------------------------------------------------------------------------
