// ─────────────────────────────────────────────────────────────
// data/locations_data.dart
// Liste statique de tous les POI du campus
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/campus_models.dart';

const List<CampusLocation> kLocations = [
  // ── Amphithéâtres ───────────────────────────────────────────
  CampusLocation(id:'A4', label:'Amphi 4',       subtitle:'Amphithéâtre 4',         category:MarkerCategory.amphis,   left:0.450, top:0.075, icon:Icons.account_balance),
  CampusLocation(id:'A5', label:'Amphi 5',       subtitle:'Amphithéâtre 5',         category:MarkerCategory.amphis,   left:0.395, top:0.145, icon:Icons.school),
  CampusLocation(id:'A3', label:'Amphi 3',       subtitle:'Amphithéâtre 3',         category:MarkerCategory.amphis,   left:0.500, top:0.145, icon:Icons.school),
  CampusLocation(id:'A6', label:'Amphi 6',       subtitle:'Amphithéâtre 6',         category:MarkerCategory.amphis,   left:0.215, top:0.390, icon:Icons.school),
  CampusLocation(id:'AC', label:'Amphi centrale',subtitle:'Amphithéâtre principal', category:MarkerCategory.amphis,   left:0.450, top:0.490, icon:Icons.account_balance),
  CampusLocation(id:'A2', label:'Amphi 2',       subtitle:'Amphithéâtre 2',         category:MarkerCategory.amphis,   left:0.690, top:0.400, icon:Icons.school),

  // ── Blocs ────────────────────────────────────────────────────
  CampusLocation(
    id:'C', label:'Bloc C', subtitle:'Cour intérieure — nord-ouest',
    category:MarkerCategory.blocs, left:0.320, top:0.340, icon:Icons.apartment,
    floors:[
      Floor(name:'Rez-de-chaussée', rooms:[
        Room(code:'C01', label:'Salle C01'), Room(code:'C02', label:'Salle C02'),
        Room(code:'C03', label:'Salle C03'), Room(code:'C04', label:'Salle C04'),
      ]),
      Floor(name:'Étage 1', rooms:[
        Room(code:'C11', label:'Salle C11'), Room(code:'C12', label:'Salle C12'),
        Room(code:'C13', label:'Salle C13'), Room(code:'C14', label:'Salle C14'),
        Room(code:'C15', label:'Salle C15'), Room(code:'C16', label:'Salle C16'),
        Room(code:'WC-C1-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-C1-F', label:'Toilettes Femmes', isToilette:true),
      ]),
      Floor(name:'Étage 2', rooms:[
        Room(code:'C21', label:'Salle C21'), Room(code:'C22', label:'Salle C22'),
        Room(code:'C23', label:'Salle C23'), Room(code:'C24', label:'Salle C24'),
        Room(code:'C25', label:'Salle C25'), Room(code:'C26', label:'Salle C26'),
        Room(code:'WC-C2-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-C2-F', label:'Toilettes Femmes', isToilette:true),
      ]),
    ],
  ),
  CampusLocation(
    id:'B', label:'Bloc B', subtitle:'Cour intérieure — nord-est',
    category:MarkerCategory.blocs, left:0.600, top:0.360, icon:Icons.apartment,
    floors:[
      Floor(name:'Rez-de-chaussée', rooms:[
        Room(code:'B01', label:'Salle B01'), Room(code:'B02', label:'Salle B02'),
        Room(code:'B03', label:'Salle B03'), Room(code:'B04', label:'Salle B04'),
      ]),
      Floor(name:'Étage 1', rooms:[
        Room(code:'B11', label:'Salle B11'), Room(code:'B12', label:'Salle B12'),
        Room(code:'B13', label:'Salle B13'), Room(code:'B14', label:'Salle B14'),
        Room(code:'B15', label:'Salle B15'), Room(code:'B16', label:'Salle B16'),
        Room(code:'WC-B1-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-B1-F', label:'Toilettes Femmes', isToilette:true),
      ]),
      Floor(name:'Étage 2', rooms:[
        Room(code:'B21', label:'Salle B21'), Room(code:'B22', label:'Salle B22'),
        Room(code:'B23', label:'Salle B23'), Room(code:'B24', label:'Salle B24'),
        Room(code:'B25', label:'Salle B25'), Room(code:'B26', label:'Salle B26'),
        Room(code:'WC-B2-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-B2-F', label:'Toilettes Femmes', isToilette:true),
      ]),
    ],
  ),
  CampusLocation(
    id:'D', label:'Bloc D', subtitle:'Cour intérieure — sud-ouest',
    category:MarkerCategory.blocs, left:0.350, top:0.670, icon:Icons.apartment,
    floors:[
      Floor(name:'Rez-de-chaussée', rooms:[
        Room(code:'D01', label:'Salle D01'), Room(code:'D02', label:'Salle D02'),
        Room(code:'D03', label:'Salle D03'), Room(code:'D04', label:'Salle D04'),
      ]),
      Floor(name:'Étage 1', rooms:[
        Room(code:'D11', label:'Salle D11'), Room(code:'D12', label:'Salle D12'),
        Room(code:'D13', label:'Salle D13'), Room(code:'D14', label:'Salle D14'),
        Room(code:'D15', label:'Salle D15'), Room(code:'D16', label:'Salle D16'),
        Room(code:'WC-D1-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-D1-F', label:'Toilettes Femmes', isToilette:true),
      ]),
      Floor(name:'Étage 2', rooms:[
        Room(code:'D21', label:'Salle D21'), Room(code:'D22', label:'Salle D22'),
        Room(code:'D23', label:'Salle D23'), Room(code:'D24', label:'Salle D24'),
        Room(code:'D25', label:'Salle D25'), Room(code:'D26', label:'Salle D26'),
        Room(code:'WC-D2-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-D2-F', label:'Toilettes Femmes', isToilette:true),
      ]),
    ],
  ),
  CampusLocation(
    id:'A', label:'Bloc A', subtitle:'Cour intérieure — sud-est',
    category:MarkerCategory.blocs, left:0.560, top:0.690, icon:Icons.apartment,
    floors:[
      Floor(name:'Rez-de-chaussée', rooms:[
        Room(code:'A01', label:'Salle A01'), Room(code:'A02', label:'Salle A02'),
        Room(code:'A03', label:'Salle A03'), Room(code:'A04', label:'Salle A04'),
        Room(code:'PAP-A', label:'Papeterie (Profs)', isPapeterie:true),
      ]),
      Floor(name:'Étage 1', rooms:[
        Room(code:'A11', label:'Salle A11'), Room(code:'A12', label:'Salle A12'),
        Room(code:'A13', label:'Salle A13'), Room(code:'A14', label:'Salle A14'),
        Room(code:'A15', label:'Salle A15'), Room(code:'A16', label:'Salle A16'),
        Room(code:'WC-A1-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-A1-F', label:'Toilettes Femmes', isToilette:true),
      ]),
      Floor(name:'Étage 2', rooms:[
        Room(code:'A21', label:'Salle A21'), Room(code:'A22', label:'Salle A22'),
        Room(code:'A23', label:'Salle A23'), Room(code:'A24', label:'Salle A24'),
        Room(code:'A25', label:'Salle A25'), Room(code:'A26', label:'Salle A26'),
        Room(code:'WC-A2-H', label:'Toilettes Hommes', isToilette:true),
        Room(code:'WC-A2-F', label:'Toilettes Femmes', isToilette:true),
      ]),
    ],
  ),

  // ── Services ─────────────────────────────────────────────────
  CampusLocation(id:'MOS', label:'Mosquée',        subtitle:'Lieu de prière',          category:MarkerCategory.services,  left:0.460, top:0.250, icon:Icons.mosque),
  CampusLocation(id:'ADM', label:'Administration', subtitle:'Bâtiment administratif',  category:MarkerCategory.services,  left:0.460, top:0.720, icon:Icons.business),
  CampusLocation(id:'GUI', label:'Guichet',         subtitle:'Guichet administratif',   category:MarkerCategory.services,  left:0.215, top:0.630, icon:Icons.window),
  CampusLocation(id:'BIB', label:'Bibliothèque',   subtitle:'المكتبة',                 category:MarkerCategory.services,  left:0.255, top:0.630, icon:Icons.menu_book),
  CampusLocation(id:'SCO', label:'Scolarité',       subtitle:'Bureau de scolarité',     category:MarkerCategory.services,  left:0.210, top:0.700, icon:Icons.assignment_ind),
  CampusLocation(id:'BUV', label:'Buvette',         subtitle:'Cafétéria',               category:MarkerCategory.services,  left:0.880, top:0.290, icon:Icons.coffee),

  // ── Bâtiments ────────────────────────────────────────────────
  CampusLocation(id:'NB',  label:'Nouveau Bâtiment',         subtitle:'Bâtiment récent', category:MarkerCategory.batiments, left:0.660, top:0.210, icon:Icons.domain),
  CampusLocation(id:'CED', label:"Centre d'étude doctorale", subtitle:'Doctorat',         category:MarkerCategory.batiments, left:0.680, top:0.650, icon:Icons.science),
  CampusLocation(id:'SPT', label:'Terrain de sport',         subtitle:'Complexe sportif', category:MarkerCategory.batiments, left:0.880, top:0.150, icon:Icons.sports_soccer),

  // ── Toilettes ────────────────────────────────────────────────
  CampusLocation(id:'WC_C', label:'Toilettes Bloc C', subtitle:'Étages 1 & 2', category:MarkerCategory.toilettes, left:0.295, top:0.315, icon:Icons.wc),
  CampusLocation(id:'WC_B', label:'Toilettes Bloc B', subtitle:'Étages 1 & 2', category:MarkerCategory.toilettes, left:0.625, top:0.335, icon:Icons.wc),
  CampusLocation(id:'WC_D', label:'Toilettes Bloc D', subtitle:'Étages 1 & 2', category:MarkerCategory.toilettes, left:0.325, top:0.645, icon:Icons.wc),
  CampusLocation(id:'WC_A', label:'Toilettes Bloc A', subtitle:'Étages 1 & 2', category:MarkerCategory.toilettes, left:0.585, top:0.665, icon:Icons.wc),

  // ── Papeterie ────────────────────────────────────────────────
  CampusLocation(id:'PAP_A', label:'Papeterie', subtitle:'Pour les profs (RDC Bloc A)', category:MarkerCategory.papeterie, left:0.540, top:0.715, icon:Icons.print),
];

/// Catégories affichées dans la barre de filtre
const List<MarkerCategory> kFilterCategories = [
  MarkerCategory.tous,
  MarkerCategory.amphis,
  MarkerCategory.blocs,
  MarkerCategory.services,
  MarkerCategory.batiments,
];
