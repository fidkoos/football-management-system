import 'package:flutter/material.dart';
import 'models.dart';

const clubNameDefault = 'Manchester City';

class ClubInfo {
  final String name;
  final String short;
  final Color bg;
  final Color fg;
  const ClubInfo(this.name, this.short, this.bg, this.fg);
}

const clubInfos = [
  ClubInfo('Manchester City', 'MCI', Color(0xFF6CABDD), Colors.white),
  ClubInfo('Real Madrid', 'RMA', Colors.white, Color(0xFF1E3A8A)),
  ClubInfo('FC Barcelona', 'FCB', Color(0xFF004D98), Color(0xFFEDBB00)),
  ClubInfo('Liverpool', 'LIV', Color(0xFFC8102E), Colors.white),
  ClubInfo('Bayern Munich', 'BAY', Color(0xFFDC052D), Colors.white),
  ClubInfo('PSG', 'PSG', Color(0xFF004170), Colors.white),
  ClubInfo('Arsenal', 'ARS', Color(0xFFEF0107), Colors.white),
  ClubInfo('Inter Milan', 'INT', Color(0xFF0B1F4B), Color(0xFF3AA0FF)),
  ClubInfo('Chelsea', 'CHE', Color(0xFF034694), Colors.white),
  ClubInfo('Manchester United', 'MUN', Color(0xFFDA291C), Colors.white),
  ClubInfo('Tottenham', 'TOT', Color(0xFF132257), Colors.white),
  ClubInfo('Newcastle', 'NEW', Color(0xFF241F20), Colors.white),
  ClubInfo('Atlético Madrid', 'ATM', Color(0xFFCB3524), Colors.white),
  ClubInfo('Borussia Dortmund', 'BVB', Color(0xFFFDE100), Colors.black),
  ClubInfo('Juventus', 'JUV', Colors.black, Colors.white),
  ClubInfo('AC Milan', 'MIL', Color(0xFFFB090B), Colors.black),
  ClubInfo('Napoli', 'NAP', Color(0xFF12A0D7), Colors.white),
  ClubInfo('Bayer Leverkusen', 'LEV', Color(0xFFE32221), Colors.black),
  ClubInfo('Aston Villa', 'AVL', Color(0xFF670E36), Color(0xFF95BFE5)),
  ClubInfo('Benfica', 'BEN', Color(0xFFE30613), Colors.white),
];

ClubInfo infoOf(String name) => clubInfos.firstWhere((c) => c.name == name, orElse: () => clubInfos.first);

Position _pos(String s) => switch (s) {
      'GK' => Position.gk,
      'DEF' => Position.def,
      'MID' => Position.mid,
      _ => Position.fwd,
    };

// NOTE: ratings, ages and values are approximate estimates and squads may have changed.
// Line format: POS;Name;Rating;Age;ValueM[;ShortName]
const _raw = <String, String>{
  'Manchester City': '''
GK;Gianluigi Donnarumma;89;27;45
GK;James Trafford;79;24;30
DEF;Rúben Dias;88;29;80
DEF;Joško Gvardiol;86;25;75
DEF;John Stones;83;32;25
DEF;Nathan Aké;82;31;25
DEF;Matheus Nunes;82;28;50
DEF;Abdukodir Khusanov;80;22;40
DEF;Nico O'Reilly;80;21;45
MID;Rodri;90;30;110
MID;Bernardo Silva;86;32;60;B. Silva
MID;Phil Foden;86;26;110
MID;Tijjani Reijnders;85;28;60
MID;Rayan Cherki;84;23;70
MID;Nico González;83;24;60;N. González
MID;Mateo Kovačić;81;32;20
FWD;Erling Haaland;91;26;180
FWD;Omar Marmoush;85;27;70
FWD;Antoine Semenyo;84;26;65
FWD;Jérémy Doku;84;24;70
FWD;Savinho;82;22;60
''',
  'Real Madrid': '''
GK;Thibaut Courtois;89;34;20
GK;Andriy Lunin;80;27;25
DEF;Dani Carvajal;84;34;12
DEF;Éder Militão;84;28;40
DEF;Antonio Rüdiger;85;33;18
DEF;Dean Huijsen;79;21;55
DEF;Ferland Mendy;82;31;20
DEF;Trent Alexander-Arnold;85;28;60;Trent
MID;Jude Bellingham;89;23;180
MID;Federico Valverde;88;28;130
MID;Aurélien Tchouaméni;85;26;90
MID;Eduardo Camavinga;83;23;80
MID;Arda Güler;83;21;80
MID;Franco Mastantuono;78;18;45
FWD;Kylian Mbappé;91;27;180
FWD;Vinícius Júnior;89;26;150;Vinícius
FWD;Rodrygo;84;25;80
FWD;Endrick;76;20;45
''',
  'FC Barcelona': '''
GK;Joan García;83;25;30;J. García
GK;Wojciech Szczęsny;80;36;3
DEF;Pau Cubarsí;85;19;80
DEF;Ronald Araújo;84;27;50
DEF;Jules Koundé;86;28;70
DEF;Alejandro Balde;84;23;60
DEF;Eric García;79;26;20;E. García
DEF;Andreas Christensen;80;30;20
MID;Pedri;89;23;120
MID;Frenkie de Jong;85;29;60;De Jong
MID;Gavi;82;22;50
MID;Dani Olmo;85;28;60
MID;Fermín López;83;23;50
FWD;Lamine Yamal;90;19;180
FWD;Raphinha;88;29;90
FWD;Robert Lewandowski;83;38;8
FWD;Ferran Torres;82;26;40
FWD;Marcus Rashford;83;29;50
''',
  'Liverpool': '''
GK;Alisson;88;33;25
GK;Giorgi Mamardashvili;82;26;30
DEF;Virgil van Dijk;88;35;25;Van Dijk
DEF;Ibrahima Konaté;85;27;55
DEF;Milos Kerkez;80;23;40
DEF;Andy Robertson;82;32;15
DEF;Jeremie Frimpong;83;25;45
DEF;Joe Gomez;80;29;18
MID;Florian Wirtz;87;23;130
MID;Dominik Szoboszlai;85;26;90
MID;Alexis Mac Allister;85;27;85;Mac Allister
MID;Ryan Gravenberch;85;24;80
MID;Curtis Jones;80;25;35
FWD;Mohamed Salah;88;34;50
FWD;Alexander Isak;87;27;100
FWD;Cody Gakpo;84;27;60
FWD;Hugo Ekitiké;83;24;70
''',
  'Bayern Munich': '''
GK;Manuel Neuer;83;40;5
GK;Jonas Urbig;76;23;10
DEF;Dayot Upamecano;84;27;50
DEF;Jonathan Tah;85;30;40
DEF;Kim Min-jae;83;30;40;Min-jae
DEF;Alphonso Davies;84;25;45
DEF;Konrad Laimer;82;29;30
DEF;Josip Stanišić;80;26;25
MID;Joshua Kimmich;87;31;45
MID;Jamal Musiala;89;23;130
MID;Aleksandar Pavlović;82;22;45
MID;Leon Goretzka;82;31;20
MID;Lennart Karl;76;18;30
FWD;Harry Kane;90;33;100
FWD;Michael Olise;87;24;90
FWD;Luis Díaz;86;29;75
FWD;Serge Gnabry;82;31;25
''',
  'PSG': '''
GK;Matvey Safonov;82;27;20
GK;Lucas Chevalier;80;24;35
DEF;Achraf Hakimi;88;28;80
DEF;Marquinhos;87;32;30
DEF;Willian Pacho;84;25;50
DEF;Nuno Mendes;87;24;80
DEF;Lucas Hernandez;82;30;25
DEF;Lucas Beraldo;78;23;20
MID;Vitinha;88;26;100
MID;João Neves;86;21;100
MID;Fabián Ruiz;84;30;40
MID;Warren Zaïre-Emery;83;20;70;Zaïre-Emery
MID;Senny Mayulu;78;20;25
FWD;Ousmane Dembélé;90;29;90
FWD;Khvicha Kvaratskhelia;87;25;90
FWD;Bradley Barcola;85;24;70
FWD;Désiré Doué;86;21;90
FWD;Gonçalo Ramos;82;25;40
''',
  'Arsenal': '''
GK;David Raya;86;31;40
GK;Kepa Arrizabalaga;77;32;8;Kepa
DEF;William Saliba;88;25;90
DEF;Gabriel Magalhães;87;28;80;Gabriel
DEF;Ben White;83;29;40
DEF;Riccardo Calafiori;83;24;50
DEF;Jurriën Timber;84;25;55
DEF;Myles Lewis-Skelly;79;20;30
MID;Declan Rice;88;27;110
MID;Martin Ødegaard;88;27;100
MID;Martín Zubimendi;85;27;65
MID;Eberechi Eze;84;28;60
MID;Mikel Merino;82;30;40
FWD;Bukayo Saka;88;25;130
FWD;Viktor Gyökeres;85;28;75
FWD;Gabriel Martinelli;83;25;55
FWD;Leandro Trossard;82;31;25
FWD;Kai Havertz;83;27;50
''',
  'Inter Milan': '''
GK;Yann Sommer;83;37;8
GK;Josep Martínez;77;28;8
DEF;Alessandro Bastoni;87;27;80
DEF;Francesco Acerbi;82;38;3
DEF;Manuel Akanji;83;31;30
DEF;Denzel Dumfries;83;30;30
DEF;Federico Dimarco;85;29;50
DEF;Benjamin Pavard;81;30;20
MID;Nicolò Barella;86;29;70
MID;Hakan Çalhanoğlu;85;32;35
MID;Henrikh Mkhitaryan;80;37;4
MID;Piotr Zieliński;83;32;25
MID;Petar Sučić;78;23;25
FWD;Lautaro Martínez;87;28;100
FWD;Marcus Thuram;85;29;65
FWD;Ange-Yoan Bonny;78;22;25;Bonny
FWD;Francesco Pio Esposito;76;21;20;Esposito
''',
  'Chelsea': '''
GK;Robert Sánchez;80;29;20
GK;Filip Jørgensen;77;24;18
DEF;Levi Colwill;83;23;55
DEF;Wesley Fofana;80;25;35
DEF;Reece James;84;26;55
DEF;Marc Cucurella;83;28;40
DEF;Trevoh Chalobah;79;27;25
DEF;Malo Gusto;80;23;35
MID;Moisés Caicedo;87;25;110
MID;Enzo Fernández;86;25;90
MID;Cole Palmer;88;24;130
MID;Roméo Lavia;79;22;30
MID;Andrey Santos;79;22;30
FWD;João Pedro;84;25;65
FWD;Pedro Neto;83;26;55;Neto
FWD;Estêvão;83;19;60
FWD;Nicolas Jackson;82;25;50
''',
  'Manchester United': '''
GK;André Onana;79;30;20
GK;Senne Lammens;78;24;25
DEF;Lisandro Martínez;84;28;50
DEF;Matthijs de Ligt;82;27;35;De Ligt
DEF;Harry Maguire;80;33;10
DEF;Diogo Dalot;82;27;40
DEF;Luke Shaw;80;31;12
DEF;Leny Yoro;80;20;50
MID;Bruno Fernandes;87;32;60
MID;Casemiro;82;34;12
MID;Kobbie Mainoo;82;21;60
MID;Manuel Ugarte;80;25;35
MID;Mason Mount;80;27;30
FWD;Bryan Mbeumo;85;27;70
FWD;Matheus Cunha;85;27;70
FWD;Benjamin Šeško;83;23;65;Šeško
FWD;Amad Diallo;82;24;45;Amad
''',
  'Tottenham': '''
GK;Guglielmo Vicario;83;30;30
GK;Antonín Kinský;76;22;15
DEF;Cristian Romero;86;28;65
DEF;Micky van de Ven;85;25;65;Van de Ven
DEF;Pedro Porro;83;27;40
DEF;Destiny Udogie;82;23;40
DEF;Kevin Danso;80;28;25
DEF;Djed Spence;79;26;25
MID;João Palhinha;82;31;25
MID;Lucas Bergvall;80;20;40
MID;Rodrigo Bentancur;82;29;30
MID;James Maddison;84;30;40
MID;Xavi Simons;84;23;60
FWD;Mohammed Kudus;83;26;55
FWD;Dominic Solanke;82;29;40
FWD;Richarlison;80;29;25
FWD;Brennan Johnson;81;25;35
FWD;Wilson Odobert;79;22;30
''',
  'Newcastle': '''
GK;Nick Pope;80;34;6
GK;Aaron Ramsdale;80;28;15
DEF;Sven Botman;83;26;40
DEF;Dan Burn;80;34;8
DEF;Tino Livramento;82;24;40
DEF;Lewis Hall;81;22;40
DEF;Kieran Trippier;80;36;5
DEF;Fabian Schär;80;35;5
MID;Bruno Guimarães;86;29;80
MID;Sandro Tonali;85;26;65
MID;Joelinton;83;30;40
MID;Joe Willock;79;27;18
MID;Lewis Miley;76;20;20
FWD;Anthony Gordon;83;25;55
FWD;Nick Woltemade;82;24;60
FWD;Harvey Barnes;80;29;30
FWD;Yoane Wissa;80;29;28
''',
  'Atlético Madrid': '''
GK;Jan Oblak;87;33;25
GK;Juan Musso;80;31;10
DEF;José María Giménez;82;31;15;Giménez
DEF;Robin Le Normand;82;30;25;Le Normand
DEF;Marcos Llorente;83;31;25
DEF;Nahuel Molina;80;28;20
DEF;David Hancko;80;29;25
DEF;Matteo Ruggeri;78;24;20
MID;Koke;82;34;6
MID;Pablo Barrios;82;23;55
MID;Rodrigo De Paul;82;32;15;De Paul
MID;Johnny Cardoso;80;25;25
MID;Álex Baena;83;25;55
FWD;Julián Álvarez;88;26;120
FWD;Antoine Griezmann;85;35;20
FWD;Alexander Sørloth;82;30;25
FWD;Giuliano Simeone;80;24;30
FWD;Thiago Almada;80;25;30
''',
  'Borussia Dortmund': '''
GK;Gregor Kobel;86;29;40
GK;Alexander Meyer;76;35;3
DEF;Nico Schlotterbeck;84;27;40
DEF;Waldemar Anton;82;30;25
DEF;Ramy Bensebaini;80;31;12
DEF;Julian Ryerson;80;29;18
DEF;Niklas Süle;80;31;15
DEF;Daniel Svensson;78;24;20
MID;Felix Nmecha;82;25;40
MID;Pascal Groß;80;35;6
MID;Marcel Sabitzer;81;32;15
MID;Julian Brandt;83;30;30
MID;Jobe Bellingham;80;21;40
FWD;Serhou Guirassy;85;30;50
FWD;Karim Adeyemi;82;24;40
FWD;Maximilian Beier;80;24;30
FWD;Fábio Silva;78;24;25
''',
  'Juventus': '''
GK;Michele Di Gregorio;82;29;25
GK;Mattia Perin;77;34;3
DEF;Gleison Bremer;85;29;50
DEF;Federico Gatti;80;28;25
DEF;Pierre Kalulu;80;26;25
DEF;Andrea Cambiaso;82;26;40
DEF;Lloyd Kelly;78;28;15
DEF;Juan Cabal;79;25;20
MID;Manuel Locatelli;83;28;35
MID;Khéphren Thuram;83;25;45
MID;Teun Koopmeiners;83;28;40
MID;Weston McKennie;80;28;25
MID;Nicolás González;80;28;30;N. González
FWD;Dušan Vlahović;83;26;40
FWD;Kenan Yıldız;85;21;90;Yıldız
FWD;Jonathan David;83;26;50
FWD;Francisco Conceição;82;23;40
FWD;Loïs Openda;80;26;35
''',
  'AC Milan': '''
GK;Mike Maignan;87;31;40
GK;Pietro Terracciano;76;36;2
DEF;Fikayo Tomori;83;29;35
DEF;Matteo Gabbia;78;27;15
DEF;Strahinja Pavlović;80;25;25
DEF;Davide Calabria;77;29;10
DEF;Pervis Estupiñán;79;28;15
DEF;Zachary Athekame;76;21;12
MID;Luka Modrić;83;41;3
MID;Adrien Rabiot;85;31;35
MID;Youssouf Fofana;82;27;30
MID;Ardon Jashari;79;24;30
MID;Samuele Ricci;80;25;30
FWD;Rafael Leão;85;27;70
FWD;Christian Pulisic;84;28;50
FWD;Santiago Giménez;81;25;40
FWD;Christopher Nkunku;82;29;35
FWD;Alexis Saelemaekers;79;27;20
''',
  'Napoli': '''
GK;Alex Meret;80;29;15
GK;Vanja Milinković-Savić;78;29;10
DEF;Alessandro Buongiorno;83;27;40
DEF;Amir Rrahmani;82;32;20
DEF;Giovanni Di Lorenzo;82;33;12
DEF;Sam Beukema;81;28;30
DEF;Leonardo Spinazzola;78;33;6
DEF;Mathías Olivera;79;28;18
MID;Scott McTominay;86;30;50
MID;Kevin De Bruyne;86;35;20;De Bruyne
MID;Stanislav Lobotka;83;31;25
MID;Billy Gilmour;79;25;20
MID;Frank Anguissa;82;30;25
FWD;Romelu Lukaku;82;33;12
FWD;Rasmus Højlund;79;23;35
FWD;David Neres;81;29;25
FWD;Noa Lang;80;27;25
FWD;Lorenzo Lucca;78;26;22
''',
  'Bayer Leverkusen': '''
GK;Mark Flekken;79;33;8
GK;Lennart Grill;76;27;6
DEF;Edmond Tapsoba;82;27;35
DEF;Loïc Badé;79;26;20
DEF;Jarell Quansah;79;23;25
DEF;Alejandro Grimaldo;85;31;40
DEF;Jeanuël Belocian;77;20;20
DEF;Nordi Mukiele;79;29;18
MID;Exequiel Palacios;82;27;30
MID;Robert Andrich;80;32;12
MID;Aleix García;82;29;30
MID;Malik Tillman;80;24;30
MID;Ibrahim Maza;80;21;35
FWD;Patrik Schick;82;30;28
FWD;Nathan Tella;78;27;15
FWD;Christian Kofane;77;20;25
FWD;Eliesse Ben Seghir;79;21;30
''',
  'Aston Villa': '''
GK;Emiliano Martínez;87;34;25;E. Martínez
GK;Marco Bizot;77;35;3
DEF;Pau Torres;82;29;30
DEF;Ezri Konsa;82;29;35
DEF;Matty Cash;82;29;30
DEF;Lucas Digne;80;33;8
DEF;Ian Maatsen;80;24;30
DEF;Tyrone Mings;78;33;5
MID;Youri Tielemans;83;29;40
MID;Boubacar Kamara;84;27;50
MID;John McGinn;81;32;20
MID;Morgan Rogers;85;24;80
MID;Amadou Onana;82;25;40
FWD;Ollie Watkins;83;30;40
FWD;Leon Bailey;80;29;18
FWD;Donyell Malen;81;27;35
FWD;Jadon Sancho;80;26;25
FWD;Emi Buendía;78;29;15
''',
  'Benfica': '''
GK;Anatoliy Trubin;82;25;30
GK;Samuel Soares;76;25;10
DEF;Nicolás Otamendi;80;38;2
DEF;António Silva;83;23;50
DEF;Alexander Bah;79;28;15
DEF;Tomás Araújo;78;24;20
DEF;Amar Dedić;79;24;20
DEF;Samuel Dahl;76;23;10
MID;Florentino Luís;80;27;25;Florentino
MID;Orkun Kökçü;83;25;40
MID;Richard Ríos;80;26;30
MID;Leandro Barreiro;78;26;15
MID;Fredrik Aursnes;79;28;15
FWD;Vangelis Pavlidis;82;28;30
FWD;Kerem Aktürkoğlu;81;28;25;Aktürkoğlu
FWD;Andreas Schjelderup;79;22;25
FWD;Rafa Silva;80;33;8
''',
};

Map<String, List<Player>> buildSquads() {
  int id = 0;
  final out = <String, List<Player>>{};
  _raw.forEach((club, text) {
    final list = <Player>[];
    int gks = 0;
    for (final line in text.trim().split('\n')) {
      final f = line.trim().split(';');
      if (f.length < 5) continue;
      final pos = _pos(f[0]);
      int number;
      if (pos == Position.gk) {
        number = gks == 0 ? 1 : 31;
        gks++;
      } else {
        number = list.length + 1;
      }
      list.add(Player(
        id: ++id,
        name: f[1],
        nick: f.length > 5 ? f[5] : null,
        position: pos,
        number: number,
        age: int.parse(f[3]),
        rating: int.parse(f[2]),
        value: double.parse(f[4]),
        club: club,
      ));
    }
    out[club] = list;
  });
  return out;
}