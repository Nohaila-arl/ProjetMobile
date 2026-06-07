// ─────────────────────────────────────────────────────────────
// data/graph_data.dart
// Nœuds et arêtes du graphe piéton du campus
// ─────────────────────────────────────────────────────────────

import '../models/campus_models.dart';

class GraphEdge {
  final String a, b;
  const GraphEdge(this.a, this.b);
}

const List<GraphNode> kGraphNodes = [
  // Axe central vertical
  GraphNode(id: 'P_AX_0',  left: 0.455, top: 0.075),
  GraphNode(id: 'P_AX_1',  left: 0.455, top: 0.150),
  GraphNode(id: 'P_AX_2',  left: 0.455, top: 0.220),
  GraphNode(id: 'P_AX_3',  left: 0.455, top: 0.300),
  GraphNode(id: 'P_AX_4',  left: 0.455, top: 0.370),
  GraphNode(id: 'P_AX_5',  left: 0.455, top: 0.420),
  GraphNode(id: 'P_AX_6',  left: 0.455, top: 0.490),
  GraphNode(id: 'P_AX_7',  left: 0.455, top: 0.560),
  GraphNode(id: 'P_AX_8',  left: 0.455, top: 0.620),
  GraphNode(id: 'P_AX_9',  left: 0.455, top: 0.720),
  GraphNode(id: 'P_AX_10', left: 0.455, top: 0.800),
  // Allée Nord
  GraphNode(id: 'P_N_1', left: 0.240, top: 0.150),
  GraphNode(id: 'P_N_2', left: 0.310, top: 0.150),
  GraphNode(id: 'P_N_3', left: 0.390, top: 0.150),
  GraphNode(id: 'P_N_5', left: 0.520, top: 0.150),
  GraphNode(id: 'P_N_6', left: 0.600, top: 0.150),
  GraphNode(id: 'P_N_7', left: 0.680, top: 0.150),
  GraphNode(id: 'P_N_8', left: 0.760, top: 0.150),
  // Allée Centre
  GraphNode(id: 'P_C_1', left: 0.180, top: 0.300),
  GraphNode(id: 'P_C_2', left: 0.240, top: 0.300),
  GraphNode(id: 'P_C_3', left: 0.310, top: 0.300),
  GraphNode(id: 'P_C_4', left: 0.380, top: 0.300),
  GraphNode(id: 'P_C_6', left: 0.530, top: 0.300),
  GraphNode(id: 'P_C_7', left: 0.600, top: 0.300),
  GraphNode(id: 'P_C_8', left: 0.670, top: 0.300),
  GraphNode(id: 'P_C_9', left: 0.740, top: 0.300),
  // Allée Sud
  GraphNode(id: 'P_S_1', left: 0.180, top: 0.620),
  GraphNode(id: 'P_S_2', left: 0.240, top: 0.620),
  GraphNode(id: 'P_S_3', left: 0.310, top: 0.620),
  GraphNode(id: 'P_S_4', left: 0.390, top: 0.620),
  GraphNode(id: 'P_S_6', left: 0.520, top: 0.620),
  GraphNode(id: 'P_S_7', left: 0.600, top: 0.620),
  GraphNode(id: 'P_S_8', left: 0.680, top: 0.620),
  GraphNode(id: 'P_S_9', left: 0.760, top: 0.620),
  // Allées Ouest
  GraphNode(id: 'P_W_1', left: 0.240, top: 0.220),
  GraphNode(id: 'P_W_2', left: 0.240, top: 0.420),
  GraphNode(id: 'P_W_3', left: 0.240, top: 0.520),
  // Allées Est
  GraphNode(id: 'P_E_1', left: 0.740, top: 0.220),
  GraphNode(id: 'P_E_2', left: 0.740, top: 0.420),
  GraphNode(id: 'P_E_3', left: 0.740, top: 0.520),
  // Accès extérieurs
  GraphNode(id: 'P_EXT_1', left: 0.830, top: 0.150),
  GraphNode(id: 'P_EXT_2', left: 0.830, top: 0.290),
  // POI (reliés au graphe)
  GraphNode(id: 'A4',    left: 0.450, top: 0.075),
  GraphNode(id: 'A5',    left: 0.395, top: 0.145),
  GraphNode(id: 'A3',    left: 0.500, top: 0.145),
  GraphNode(id: 'A6',    left: 0.215, top: 0.390),
  GraphNode(id: 'AC',    left: 0.450, top: 0.490),
  GraphNode(id: 'A2',    left: 0.690, top: 0.400),
  GraphNode(id: 'C',     left: 0.320, top: 0.340),
  GraphNode(id: 'B',     left: 0.600, top: 0.360),
  GraphNode(id: 'D',     left: 0.350, top: 0.670),
  GraphNode(id: 'A',     left: 0.560, top: 0.690),
  GraphNode(id: 'MOS',   left: 0.460, top: 0.250),
  GraphNode(id: 'ADM',   left: 0.460, top: 0.720),
  GraphNode(id: 'GUI',   left: 0.215, top: 0.630),
  GraphNode(id: 'BIB',   left: 0.255, top: 0.630),
  GraphNode(id: 'SCO',   left: 0.210, top: 0.700),
  GraphNode(id: 'BUV',   left: 0.880, top: 0.290),
  GraphNode(id: 'NB',    left: 0.660, top: 0.210),
  GraphNode(id: 'CED',   left: 0.680, top: 0.650),
  GraphNode(id: 'SPT',   left: 0.880, top: 0.150),
  GraphNode(id: 'WC_C',  left: 0.320, top: 0.340),
  GraphNode(id: 'WC_B',  left: 0.600, top: 0.360),
  GraphNode(id: 'WC_D',  left: 0.350, top: 0.670),
  GraphNode(id: 'WC_A',  left: 0.560, top: 0.690),
  GraphNode(id: 'PAP_A', left: 0.560, top: 0.690),
];

const List<GraphEdge> kGraphEdges = [
  // Axe vertical
  GraphEdge('P_AX_0','P_AX_1'), GraphEdge('P_AX_1','P_AX_2'),
  GraphEdge('P_AX_2','P_AX_3'), GraphEdge('P_AX_3','P_AX_4'),
  GraphEdge('P_AX_4','P_AX_5'), GraphEdge('P_AX_5','P_AX_6'),
  GraphEdge('P_AX_6','P_AX_7'), GraphEdge('P_AX_7','P_AX_8'),
  GraphEdge('P_AX_8','P_AX_9'), GraphEdge('P_AX_9','P_AX_10'),
  // Nord
  GraphEdge('P_N_1','P_N_2'), GraphEdge('P_N_2','P_N_3'),
  GraphEdge('P_N_3','P_AX_1'), GraphEdge('P_AX_1','P_N_5'),
  GraphEdge('P_N_5','P_N_6'), GraphEdge('P_N_6','P_N_7'),
  GraphEdge('P_N_7','P_N_8'), GraphEdge('P_N_8','P_EXT_1'),
  // Centre
  GraphEdge('P_C_1','P_C_2'), GraphEdge('P_C_2','P_C_3'),
  GraphEdge('P_C_3','P_C_4'), GraphEdge('P_C_4','P_AX_3'),
  GraphEdge('P_AX_3','P_C_6'), GraphEdge('P_C_6','P_C_7'),
  GraphEdge('P_C_7','P_C_8'), GraphEdge('P_C_8','P_C_9'),
  GraphEdge('P_C_9','P_EXT_2'),
  // Sud
  GraphEdge('P_S_1','P_S_2'), GraphEdge('P_S_2','P_S_3'),
  GraphEdge('P_S_3','P_S_4'), GraphEdge('P_S_4','P_AX_8'),
  GraphEdge('P_AX_8','P_S_6'), GraphEdge('P_S_6','P_S_7'),
  GraphEdge('P_S_7','P_S_8'), GraphEdge('P_S_8','P_S_9'),
  // Ouest
  GraphEdge('P_N_1','P_W_1'), GraphEdge('P_W_1','P_C_2'),
  GraphEdge('P_C_2','P_W_2'), GraphEdge('P_W_2','P_W_3'),
  GraphEdge('P_W_3','P_S_2'),
  // Est
  GraphEdge('P_N_8','P_E_1'), GraphEdge('P_E_1','P_C_9'),
  GraphEdge('P_C_9','P_E_2'), GraphEdge('P_E_2','P_E_3'),
  GraphEdge('P_E_3','P_S_9'),
  // Extérieurs
  GraphEdge('P_EXT_1','P_EXT_2'), GraphEdge('P_EXT_1','SPT'),
  GraphEdge('P_EXT_2','BUV'),
  // POI → graphe
  GraphEdge('A4','P_AX_0'),
  GraphEdge('A5','P_N_3'),   GraphEdge('A5','P_AX_1'),
  GraphEdge('A3','P_N_5'),   GraphEdge('A3','P_AX_1'),
  GraphEdge('A6','P_C_1'),   GraphEdge('A6','P_W_2'),
  GraphEdge('AC','P_AX_5'),  GraphEdge('AC','P_AX_6'),
  GraphEdge('A2','P_C_8'),   GraphEdge('A2','P_E_2'),
  GraphEdge('C','P_C_3'),    GraphEdge('C','P_C_4'),
  GraphEdge('B','P_C_6'),    GraphEdge('B','P_C_7'),
  GraphEdge('D','P_S_3'),    GraphEdge('D','P_S_4'),
  GraphEdge('A','P_S_6'),    GraphEdge('A','P_S_7'),
  GraphEdge('MOS','P_AX_2'), GraphEdge('MOS','P_AX_3'),
  GraphEdge('ADM','P_AX_9'),
  GraphEdge('GUI','P_S_1'),  GraphEdge('GUI','P_S_2'),
  GraphEdge('BIB','P_S_2'),
  GraphEdge('SCO','P_S_1'),
  GraphEdge('NB','P_N_6'),   GraphEdge('NB','P_N_7'),
  GraphEdge('CED','P_S_7'),  GraphEdge('CED','P_S_8'),
  GraphEdge('WC_C','P_C_3'), GraphEdge('WC_C','P_C_4'),
  GraphEdge('WC_B','P_C_6'), GraphEdge('WC_B','P_C_7'),
  GraphEdge('WC_D','P_S_3'), GraphEdge('WC_D','P_S_4'),
  GraphEdge('WC_A','P_S_6'), GraphEdge('WC_A','P_S_7'),
  GraphEdge('PAP_A','P_S_6'),GraphEdge('PAP_A','P_S_7'),
];
