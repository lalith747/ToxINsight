import { useEffect, useRef } from 'react';

/* ─── Dataset ───────────────────────────────────────────────────────────────── */
const SNAKE_DATA = {"meta":{"total_species":237,"total_families":6,"total_countries":124},"families":[{"name":"Viperidae","color":"#f87171","count":128},{"name":"Elapidae","color":"#60a5fa","count":88},{"name":"Colubridae","color":"#34d399","count":12},{"name":"Lamprophiidae","color":"#c084fc","count":2},{"name":"Homalopsidae","color":"#22d3ee","count":2},{"name":"Unclassified","color":"#94a3b8","count":5}],"species":[{"id":0,"family":"Viperidae","scientific_name":"Agkistrodon bilineatus","common_name":"Cantil","countries":["Mexico","Belize","Guatemala","Honduras","El Salvador","Nicaragua","Costa Rica"],"iso_codes":[484,84,320,340,222,558,188],"range_note":null},{"id":1,"family":"Viperidae","scientific_name":"Agkistrodon conanti","common_name":"Florida cottonmouth","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":2,"family":"Viperidae","scientific_name":"Agkistrodon contortrix contortrix","common_name":"Southern copperhead","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":3,"family":"Viperidae","scientific_name":"Agkistrodon contortrix laticinctus","common_name":"Broad-banded copperhead","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":4,"family":"Viperidae","scientific_name":"Agkistrodon piscivorus leucostoma","common_name":"Western cottonmouth","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":5,"family":"Viperidae","scientific_name":"Agkistrodon piscivorus piscivorus","common_name":"Eastern cottonmouth","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":6,"family":"Viperidae","scientific_name":"Bitis arietans","common_name":"African puff adder","countries":["Saudi Arabia","Yemen","Nigeria","Kenya","South Africa","Tanzania"],"iso_codes":[682,887,566,404,710,834],"range_note":null},{"id":7,"family":"Viperidae","scientific_name":"Bitis caudalis","common_name":"Horned adder","countries":["Namibia","South Africa","Botswana","Angola"],"iso_codes":[516,710,72,24],"range_note":null},{"id":8,"family":"Viperidae","scientific_name":"Bitis gabonica","common_name":"Gaboon adder","countries":["Tanzania","Mozambique","Kenya","Malawi","Zimbabwe","South Africa"],"iso_codes":[834,508,404,454,716,710],"range_note":null},{"id":9,"family":"Viperidae","scientific_name":"Bitis nasicornis","common_name":"Rhinoceros adder","countries":["Guinea","Ghana","Nigeria","Cameroon","Dem. Rep. Congo","Uganda"],"iso_codes":[324,288,566,120,180,800],"range_note":null},{"id":10,"family":"Viperidae","scientific_name":"Bitis rhinoceros","common_name":"West African gaboon viper","countries":["Guinea","Sierra Leone","Liberia","C\u00f4te d'Ivoire","Ghana","Togo","Nigeria"],"iso_codes":[324,694,430,384,288,768,566],"range_note":null},{"id":11,"family":"Viperidae","scientific_name":"Bothriechis lateralis","common_name":"Side-striped palm pitviper","countries":["Costa Rica","Panama"],"iso_codes":[188,591],"range_note":null},{"id":12,"family":"Viperidae","scientific_name":"Bothriechis nigroviridis","common_name":"Black-speckled palm pit viper","countries":["Costa Rica","Panama"],"iso_codes":[188,591],"range_note":null},{"id":13,"family":"Viperidae","scientific_name":"Bothriechis schlegelii","common_name":"Eyelash palm pitviper","countries":["Mexico","Guatemala","Belize","Honduras","Nicaragua","Costa Rica","Panama","Colombia","Ecuador","Venezuela"],"iso_codes":[484,320,84,340,558,188,591,170,218,862],"range_note":null},{"id":14,"family":"Viperidae","scientific_name":"Bothrocophias andianus","common_name":"Andean lancehead","countries":["Peru","Bolivia"],"iso_codes":[604,68],"range_note":null},{"id":15,"family":"Viperidae","scientific_name":"Bothrocophias hyoprora","common_name":"Amazonian hognose viper","countries":["Colombia","Ecuador","Peru","Brazil","Venezuela"],"iso_codes":[170,218,604,76,862],"range_note":null},{"id":16,"family":"Viperidae","scientific_name":"Bothrops alternatus","common_name":"Urutu","countries":["Argentina","Brazil","Paraguay","Uruguay","Bolivia"],"iso_codes":[32,76,600,858,68],"range_note":null},{"id":17,"family":"Viperidae","scientific_name":"Bothrops ammodytoides","common_name":"Yararanata","countries":["Argentina","Chile"],"iso_codes":[32,152],"range_note":null},{"id":18,"family":"Viperidae","scientific_name":"Bothrops asper","common_name":"Terciopelo","countries":["Mexico","Belize","Guatemala","Honduras","El Salvador","Nicaragua","Costa Rica","Panama","Colombia","Ecuador","Venezuela"],"iso_codes":[484,84,320,340,222,558,188,591,170,218,862],"range_note":null},{"id":19,"family":"Viperidae","scientific_name":"Bothrops atrox","common_name":"Barba amarilla","countries":["Brazil","Colombia","Venezuela","Ecuador","Peru","Bolivia","Guyana","Suriname","French Guiana","Trinidad and Tobago"],"iso_codes":[76,170,862,218,604,68,328,740,254,780],"range_note":null},{"id":20,"family":"Viperidae","scientific_name":"Bothrops barnetti","common_name":"Barnett's lancehead","countries":["Peru"],"iso_codes":[604],"range_note":null},{"id":21,"family":"Viperidae","scientific_name":"Bothrops bilineatus smaragdinus","common_name":"Two-striped forest-pitviper","countries":["Brazil","Peru","Bolivia","Colombia","Ecuador"],"iso_codes":[76,604,68,170,218],"range_note":null},{"id":22,"family":"Viperidae","scientific_name":"Bothrops brazili","common_name":"Brazil's lancehead","countries":["Brazil","Peru","Bolivia","Ecuador","Colombia"],"iso_codes":[76,604,68,218,170],"range_note":null},{"id":23,"family":"Viperidae","scientific_name":"Bothrops cotiara","common_name":"Cotiara","countries":["Brazil","Argentina","Paraguay"],"iso_codes":[76,32,600],"range_note":null},{"id":24,"family":"Viperidae","scientific_name":"Bothrops diporus","common_name":"Chaco lancehead","countries":["Argentina","Paraguay","Bolivia","Brazil"],"iso_codes":[32,600,68,76],"range_note":null},{"id":25,"family":"Viperidae","scientific_name":"Bothrops erythromelas","common_name":"Caatinga lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":26,"family":"Viperidae","scientific_name":"Bothrops fonsecai","common_name":"Fonseca's lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":27,"family":"Viperidae","scientific_name":"Bothrops insularis","common_name":"Golden lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":"Ilha da Queimada Grande"},{"id":28,"family":"Viperidae","scientific_name":"Bothrops jararaca","common_name":"Jararaca","countries":["Brazil","Argentina","Paraguay"],"iso_codes":[76,32,600],"range_note":null},{"id":29,"family":"Viperidae","scientific_name":"Bothrops jararacussu","common_name":"Jararacussu","countries":["Brazil","Argentina","Paraguay"],"iso_codes":[76,32,600],"range_note":null},{"id":30,"family":"Viperidae","scientific_name":"Bothrops leucurus","common_name":"Whitetail lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":31,"family":"Viperidae","scientific_name":"Bothrops marajoensis","common_name":"Marajo lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":32,"family":"Viperidae","scientific_name":"Bothrops mattogrossensis","common_name":"Pitviper","countries":["Brazil","Bolivia","Paraguay","Argentina"],"iso_codes":[76,68,600,32],"range_note":null},{"id":33,"family":"Viperidae","scientific_name":"Bothrops moojeni","common_name":"Lance-headed viper","countries":["Brazil","Paraguay","Bolivia","Argentina"],"iso_codes":[76,600,68,32],"range_note":null},{"id":34,"family":"Viperidae","scientific_name":"Bothrops neuwiedi urutu","common_name":"Neuwied's lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":35,"family":"Viperidae","scientific_name":"Bothrops pauloensis","common_name":"Neuwied's lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":36,"family":"Viperidae","scientific_name":"Bothrops pictus","common_name":"Desert lancehead","countries":["Peru"],"iso_codes":[604],"range_note":null},{"id":37,"family":"Viperidae","scientific_name":"Bothrops pirajai","common_name":"Piraja's lancehead","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":38,"family":"Viperidae","scientific_name":"Calloselasma rhodostoma","common_name":"Malayan pit viper","countries":["Thailand","Cambodia","Vietnam","Laos","Malaysia","Indonesia"],"iso_codes":[764,116,704,418,458,360],"range_note":"Java"},{"id":39,"family":"Viperidae","scientific_name":"Causus rhombeatus","common_name":"Rhombic night adder","countries":["South Africa","Zimbabwe","Kenya","Tanzania","Mozambique"],"iso_codes":[710,716,404,834,508],"range_note":null},{"id":40,"family":"Viperidae","scientific_name":"Cerastes cerastes","common_name":"Horned desert viper","countries":["Egypt","Libya","Algeria","Morocco","Tunisia","Israel","Saudi Arabia"],"iso_codes":[818,434,12,504,788,376,682],"range_note":null},{"id":41,"family":"Viperidae","scientific_name":"Cerastes vipera","common_name":"Sahara sand viper","countries":["Egypt","Libya","Algeria","Morocco","Israel"],"iso_codes":[818,434,12,504,376],"range_note":null},{"id":42,"family":"Viperidae","scientific_name":"Cerrophidion godmani","common_name":"Porthidium godmani","countries":["Mexico","Guatemala","Honduras","El Salvador","Nicaragua","Costa Rica"],"iso_codes":[484,320,340,222,558,188],"range_note":null},{"id":43,"family":"Viperidae","scientific_name":"Cerrophidion sasai","common_name":"Costa Rica montane pitviper","countries":["Costa Rica","Panama"],"iso_codes":[188,591],"range_note":null},{"id":44,"family":"Viperidae","scientific_name":"Craspedocephalus borneensis","common_name":"Borneo pit viper","countries":["Malaysia","Indonesia","Brunei"],"iso_codes":[458,360,96],"range_note":"Borneo"},{"id":45,"family":"Viperidae","scientific_name":"Craspedocephalus gramineus","common_name":"Bamboo pit viper","countries":["India","Sri Lanka"],"iso_codes":[356,144],"range_note":null},{"id":46,"family":"Viperidae","scientific_name":"Craspedocephalus puniceus","common_name":"Flat-nosed pitviper","countries":["Malaysia","Indonesia","Brunei"],"iso_codes":[458,360,96],"range_note":"Borneo"},{"id":47,"family":"Viperidae","scientific_name":"Crotalus adamanteus","common_name":"Eastern diamondback rattlesnake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":48,"family":"Viperidae","scientific_name":"Crotalus atrox","common_name":"Western diamondback rattlesnake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":49,"family":"Viperidae","scientific_name":"Crotalus basiliscus","common_name":"Mexican west-coast rattlesnake","countries":["Mexico"],"iso_codes":[484],"range_note":null},{"id":50,"family":"Viperidae","scientific_name":"Crotalus cerastes cerastes","common_name":"Mojave desert sidewinder","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":51,"family":"Viperidae","scientific_name":"Crotalus cerberus","common_name":"Arizona black rattlesnake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":52,"family":"Viperidae","scientific_name":"Crotalus durissus cumanensis","common_name":"South American rattlesnake","countries":["Venezuela","Colombia"],"iso_codes":[862,170],"range_note":null},{"id":53,"family":"Viperidae","scientific_name":"Crotalus durissus durissus","common_name":"Central American rattlesnake","countries":["Suriname","Guyana","French Guiana","Brazil","Venezuela"],"iso_codes":[740,328,254,76,862],"range_note":null},{"id":54,"family":"Viperidae","scientific_name":"Crotalus durissus ruruima","common_name":"South American rattlesnake","countries":["Venezuela","Brazil","Guyana"],"iso_codes":[862,76,328],"range_note":null},{"id":55,"family":"Viperidae","scientific_name":"Crotalus durissus terrificus","common_name":"South American rattlesnake","countries":["Brazil","Argentina","Paraguay","Bolivia"],"iso_codes":[76,32,600,68],"range_note":null},{"id":56,"family":"Viperidae","scientific_name":"Crotalus horridus","common_name":"Timber rattlesnake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":57,"family":"Viperidae","scientific_name":"Crotalus lepidus lepidus","common_name":"Mottled rock rattlesnake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":58,"family":"Viperidae","scientific_name":"Crotalus lutosus","common_name":"Great Basin rattlesnake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":59,"family":"Viperidae","scientific_name":"Crotalus lutosus abyssus","common_name":"Grand Canyon rattlesnake","countries":["United States of America"],"iso_codes":[840],"range_note":"Grand Canyon, Arizona"},{"id":60,"family":"Viperidae","scientific_name":"Crotalus mitchellii mitchellii","common_name":"San Lucan speckled rattlesnake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":"Baja California"},{"id":61,"family":"Viperidae","scientific_name":"Crotalus molossus molossus","common_name":"Northern black-tailed rattlesnake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":62,"family":"Viperidae","scientific_name":"Crotalus molossus nigrescens","common_name":"Black-tailed rattlesnake","countries":["Mexico"],"iso_codes":[484],"range_note":null},{"id":63,"family":"Viperidae","scientific_name":"Crotalus morulus","common_name":"Tamaulipan rock rattlesnake","countries":["Mexico"],"iso_codes":[484],"range_note":null},{"id":64,"family":"Viperidae","scientific_name":"Crotalus ruber ruber","common_name":"Red diamond rattlesnake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":65,"family":"Viperidae","scientific_name":"Crotalus scutulatus scutulatus","common_name":"Mojave rattlesnake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":66,"family":"Viperidae","scientific_name":"Crotalus simus","common_name":"Central American rattlesnake","countries":["Mexico","Guatemala","Belize","Honduras","El Salvador","Nicaragua","Costa Rica"],"iso_codes":[484,320,84,340,222,558,188],"range_note":null},{"id":67,"family":"Viperidae","scientific_name":"Crotalus tzabcan","common_name":"Yucatan neotropical rattlesnake","countries":["Mexico","Belize","Guatemala"],"iso_codes":[484,84,320],"range_note":"Yucatan Peninsula"},{"id":68,"family":"Viperidae","scientific_name":"Crotalus vegrandis","common_name":"Uracoan rattlesnake","countries":["Venezuela"],"iso_codes":[862],"range_note":null},{"id":69,"family":"Viperidae","scientific_name":"Crotalus viridis viridis","common_name":"Prairie rattlesnake","countries":["United States of America","Canada"],"iso_codes":[840,124],"range_note":null},{"id":70,"family":"Viperidae","scientific_name":"Daboia palaestinae","common_name":"Palestine viper","countries":["Israel","Lebanon","Jordan","Syria"],"iso_codes":[376,422,400,760],"range_note":null},{"id":71,"family":"Viperidae","scientific_name":"Daboia russelii","common_name":"Russell's viper","countries":["India","Sri Lanka","Pakistan","Bangladesh","Myanmar","Nepal"],"iso_codes":[356,144,586,50,104,524],"range_note":null},{"id":72,"family":"Viperidae","scientific_name":"Daboia siamensis","common_name":"Eastern Russell's viper","countries":["Myanmar","Thailand","China","Taiwan","Indonesia"],"iso_codes":[104,764,156,158,360],"range_note":"Java"},{"id":73,"family":"Viperidae","scientific_name":"Deinagkistrodon acutus","common_name":"Hundred-pace snake","countries":["China","Taiwan","Vietnam","Laos"],"iso_codes":[156,158,704,418],"range_note":null},{"id":74,"family":"Viperidae","scientific_name":"Echis carinatus","common_name":"Saw-scaled viper","countries":["India","Pakistan","Sri Lanka","Afghanistan","Iran"],"iso_codes":[356,586,144,4,364],"range_note":null},{"id":75,"family":"Viperidae","scientific_name":"Echis carinatus sochureki","common_name":"Sochurek's saw-scaled viper","countries":["Pakistan","India","Iran","Afghanistan","Saudi Arabia","United Arab Emirates","Oman"],"iso_codes":[586,356,364,4,682,784,512],"range_note":null},{"id":76,"family":"Viperidae","scientific_name":"Echis coloratus","common_name":"Carpet viper","countries":["Egypt","Israel","Jordan","Saudi Arabia","Yemen","Oman"],"iso_codes":[818,376,400,682,887,512],"range_note":null},{"id":77,"family":"Viperidae","scientific_name":"Echis leucogaster","common_name":"Roman's saw-scaled viper","countries":["Mali","Mauritania","Niger","Senegal","Burkina Faso"],"iso_codes":[466,478,562,686,854],"range_note":null},{"id":78,"family":"Viperidae","scientific_name":"Echis multisquamatus","common_name":"Central Asian sand viper","countries":["Iran","Afghanistan","Turkmenistan","Uzbekistan","Tajikistan"],"iso_codes":[364,4,795,860,762],"range_note":null},{"id":79,"family":"Viperidae","scientific_name":"Echis ocellatus","common_name":"Ocellated saw-scaled viper","countries":["Nigeria","Ghana","Mali","Burkina Faso","Cameroon","C\u00f4te d'Ivoire"],"iso_codes":[566,288,466,854,120,384],"range_note":null},{"id":80,"family":"Viperidae","scientific_name":"Echis pyramidum leakeyi","common_name":"Leakey's carpet viper","countries":["Kenya","Uganda"],"iso_codes":[404,800],"range_note":null},{"id":81,"family":"Viperidae","scientific_name":"Eristicophis macmahoni","common_name":"Leaf-nosed viper","countries":["Pakistan","Afghanistan","Iran"],"iso_codes":[586,4,364],"range_note":null},{"id":82,"family":"Viperidae","scientific_name":"Gloydius blomhoffii","common_name":"Mamushi","countries":["Japan"],"iso_codes":[392],"range_note":null},{"id":83,"family":"Viperidae","scientific_name":"Gloydius brevicauda","common_name":"Korean slamosa snake","countries":["South Korea","China"],"iso_codes":[410,156],"range_note":null},{"id":84,"family":"Viperidae","scientific_name":"Gloydius halys","common_name":"Chinese water moccasin","countries":["China","Mongolia","Russia","Kazakhstan"],"iso_codes":[156,496,643,398],"range_note":null},{"id":85,"family":"Viperidae","scientific_name":"Gloydius intermedius","common_name":"Central Asian pit viper","countries":["Russia","Kazakhstan","Mongolia","China"],"iso_codes":[643,398,496,156],"range_note":null},{"id":86,"family":"Viperidae","scientific_name":"Gloydius shedaoensis","common_name":"Shedao island pit viper","countries":["China"],"iso_codes":[156],"range_note":"Shedao Island"},{"id":87,"family":"Viperidae","scientific_name":"Gloydius ussuriensis","common_name":"Ussuri mamushi","countries":["Russia","China","North Korea","South Korea"],"iso_codes":[643,156,408,410],"range_note":null},{"id":88,"family":"Viperidae","scientific_name":"Lachesis acrochorda","common_name":"Chocoan bushmaster","countries":["Colombia","Ecuador","Panama"],"iso_codes":[170,218,591],"range_note":null},{"id":89,"family":"Viperidae","scientific_name":"Lachesis muta muta","common_name":"Bushmaster","countries":["Brazil","Peru","Venezuela","Guyana","Suriname","French Guiana"],"iso_codes":[76,604,862,328,740,254],"range_note":null},{"id":90,"family":"Viperidae","scientific_name":"Lachesis muta rhombeata","common_name":"Atlantic forest bushmaster","countries":["Brazil"],"iso_codes":[76],"range_note":null},{"id":91,"family":"Viperidae","scientific_name":"Lachesis stenophrys","common_name":"Central American bushmaster","countries":["Costa Rica","Panama","Nicaragua","Honduras"],"iso_codes":[188,591,558,340],"range_note":null},{"id":92,"family":"Viperidae","scientific_name":"Macrovipera lebetina obtusa","common_name":"Levant blunt-nosed viper","countries":["Armenia","Azerbaijan","Iran","Turkey"],"iso_codes":[51,31,364,792],"range_note":null},{"id":93,"family":"Viperidae","scientific_name":"Macrovipera lebetina transmediterranea","common_name":"Blunt-nosed viper","countries":["Algeria","Tunisia"],"iso_codes":[12,788],"range_note":null},{"id":94,"family":"Viperidae","scientific_name":"Macrovipera lebetinus","common_name":"Levantine viper","countries":["Turkey","Cyprus","Syria","Lebanon"],"iso_codes":[792,196,760,422],"range_note":null},{"id":95,"family":"Viperidae","scientific_name":"Metlapilcoatlus mexicanus","common_name":"Central American jumping pitviper","countries":["Mexico"],"iso_codes":[484],"range_note":null},{"id":96,"family":"Viperidae","scientific_name":"Metlapilcoatlus nummifer","common_name":"Mexican jumping pitviper","countries":["Mexico","Guatemala"],"iso_codes":[484,320],"range_note":null},{"id":97,"family":"Viperidae","scientific_name":"Ophryacus sphenophrys","common_name":"Broad-horned pitviper","countries":["Mexico"],"iso_codes":[484],"range_note":null},{"id":98,"family":"Viperidae","scientific_name":"Ovophis monticola","common_name":"Chinese mountain pitviper","countries":["China","India","Nepal","Myanmar","Thailand","Vietnam","Taiwan"],"iso_codes":[156,356,524,104,764,704,158],"range_note":null},{"id":99,"family":"Viperidae","scientific_name":"Ovophis okinavensis","common_name":"Ryukyu Island pit viper","countries":["Japan"],"iso_codes":[392],"range_note":"Ryukyu Islands"},{"id":100,"family":"Viperidae","scientific_name":"Porthidium nasutum","common_name":"Hognosed pitviper","countries":["Mexico","Belize","Guatemala","Honduras","Nicaragua","Costa Rica","Panama","Colombia"],"iso_codes":[484,84,320,340,558,188,591,170],"range_note":null},{"id":101,"family":"Viperidae","scientific_name":"Porthidium ophryomegas","common_name":"Slender hognose viper","countries":["Guatemala","El Salvador","Honduras","Nicaragua","Costa Rica"],"iso_codes":[320,222,340,558,188],"range_note":null},{"id":102,"family":"Viperidae","scientific_name":"Proatheris superciliaris","common_name":"Lowland swamp viper","countries":["Tanzania","Malawi","Mozambique","Zambia"],"iso_codes":[834,454,508,894],"range_note":null},{"id":103,"family":"Viperidae","scientific_name":"Protobothrops elegans","common_name":"Elegant pitviper","countries":["Japan"],"iso_codes":[392],"range_note":"Ryukyu Islands"},{"id":104,"family":"Viperidae","scientific_name":"Protobothrops flavoviridis","common_name":"Habu","countries":["Japan"],"iso_codes":[392],"range_note":"Ryukyu Islands"},{"id":105,"family":"Viperidae","scientific_name":"Protobothrops jerdonii","common_name":"Jerdon's pitviper","countries":["China","India","Myanmar","Vietnam","Nepal"],"iso_codes":[156,356,104,704,524],"range_note":null},{"id":106,"family":"Viperidae","scientific_name":"Protobothrops mangshanensis","common_name":"Mangshan pitviper","countries":["China"],"iso_codes":[156],"range_note":null},{"id":107,"family":"Viperidae","scientific_name":"Protobothrops mucrosquamatus","common_name":"Taiwan habu","countries":["Taiwan","China","Vietnam","Myanmar","Laos"],"iso_codes":[158,156,704,104,418],"range_note":null},{"id":108,"family":"Viperidae","scientific_name":"Protobothrops tokarensis","common_name":"Tokara habu","countries":["Japan"],"iso_codes":[392],"range_note":"Tokara Islands"},{"id":109,"family":"Viperidae","scientific_name":"Pseudocerastes fieldi","common_name":"Field's horned viper","countries":["Israel","Jordan","Saudi Arabia","Iraq"],"iso_codes":[376,400,682,368],"range_note":null},{"id":110,"family":"Viperidae","scientific_name":"Pseudocerastes persicus","common_name":"Persian horned viper","countries":["Iran","Iraq","Pakistan"],"iso_codes":[364,368,586],"range_note":null},{"id":111,"family":"Viperidae","scientific_name":"Sistrurus catenatus edwardsii","common_name":"Desert massasauga","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":112,"family":"Viperidae","scientific_name":"Sistrurus miliarius barbouri","common_name":"Dusky pygmy rattlesnake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":113,"family":"Viperidae","scientific_name":"Sistrurus miliarius streckeri","common_name":"Western pygmy rattlesnake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":114,"family":"Viperidae","scientific_name":"Sistrurus tergeminus","common_name":"Western massasauga","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":115,"family":"Viperidae","scientific_name":"Trimeresurus albolabris","common_name":"White-lipped pit viper","countries":["India","Bangladesh","China","Thailand","Vietnam","Myanmar"],"iso_codes":[356,50,156,764,704,104],"range_note":null},{"id":116,"family":"Viperidae","scientific_name":"Trimeresurus gracilis","common_name":"Kikuchi habu","countries":["Taiwan"],"iso_codes":[158],"range_note":null},{"id":117,"family":"Viperidae","scientific_name":"Trimeresurus purpureomaculatus","common_name":"Mangrove pit viper","countries":["India","Bangladesh","Myanmar","Thailand","Malaysia","Indonesia"],"iso_codes":[356,50,104,764,458,360],"range_note":null},{"id":118,"family":"Viperidae","scientific_name":"Trimeresurus stejnegeri","common_name":"Chinese green tree viper","countries":["China","Taiwan","Vietnam","Laos"],"iso_codes":[156,158,704,418],"range_note":null},{"id":119,"family":"Viperidae","scientific_name":"Tropidolaemus wagleri","common_name":"Wagler's pit viper","countries":["Malaysia","Indonesia","Thailand","Philippines"],"iso_codes":[458,360,764,608],"range_note":null},{"id":120,"family":"Viperidae","scientific_name":"Vipera ammodytes ammodytes","common_name":"Western sand viper","countries":["Italy","Slovenia","Austria","Croatia"],"iso_codes":[380,705,40,191],"range_note":null},{"id":121,"family":"Viperidae","scientific_name":"Vipera ammodytes meridionalis","common_name":"Eastern sand viper","countries":["Greece","North Macedonia","Bulgaria","Turkey"],"iso_codes":[300,807,100,792],"range_note":null},{"id":122,"family":"Viperidae","scientific_name":"Vipera aspis aspis","common_name":"Aspic viper","countries":["France","Italy","Switzerland"],"iso_codes":[250,380,756],"range_note":null},{"id":123,"family":"Viperidae","scientific_name":"Vipera aspis zinnikeri","common_name":"Asp viper","countries":["France"],"iso_codes":[250],"range_note":"Pyrenees"},{"id":124,"family":"Viperidae","scientific_name":"Vipera berus","common_name":"Common European adder","countries":["United Kingdom","France","Germany","Poland","Sweden","Russia","Kazakhstan","Mongolia","China","North Korea","South Korea"],"iso_codes":[826,250,276,616,752,643,398,496,156,408,410],"range_note":"Widespread across Europe and Asia"},{"id":125,"family":"Viperidae","scientific_name":"Vipera berus berus","common_name":"Common viper","countries":["United Kingdom","France","Germany","Poland","Sweden","Russia"],"iso_codes":[826,250,276,616,752,643],"range_note":"Widespread across Europe and western Russia"},{"id":126,"family":"Viperidae","scientific_name":"Vipera nikolskii","common_name":"Nikolsky's adder","countries":["Russia","Ukraine"],"iso_codes":[643,804],"range_note":null},{"id":127,"family":"Viperidae","scientific_name":"Vipera renardi","common_name":"Steppe viper","countries":["Russia","Ukraine","Kazakhstan"],"iso_codes":[643,804,398],"range_note":null},{"id":128,"family":"Elapidae","scientific_name":"Acanthophis antarcticus","common_name":"Common death adder","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":129,"family":"Elapidae","scientific_name":"Acanthophis praelongus","common_name":"Northern death adder","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":130,"family":"Elapidae","scientific_name":"Acanthophis pyrrhus","common_name":"Desert death adder","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":131,"family":"Elapidae","scientific_name":"Aspidelaps lubricus","common_name":"Cape coral snake","countries":["South Africa","Namibia"],"iso_codes":[710,516],"range_note":null},{"id":132,"family":"Elapidae","scientific_name":"Aspidelaps scutatus","common_name":"Shield-nosed snake","countries":["South Africa","Mozambique","Zimbabwe"],"iso_codes":[710,508,716],"range_note":null},{"id":133,"family":"Elapidae","scientific_name":"Austrelaps labialis","common_name":"Pygmy copperhead","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":134,"family":"Elapidae","scientific_name":"Austrelaps ramsayi","common_name":"Highlands copperhead","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":135,"family":"Elapidae","scientific_name":"Austrelaps superbus","common_name":"Lowlands copperhead","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":136,"family":"Elapidae","scientific_name":"Bungarus candidus","common_name":"Malayan krait","countries":["Thailand","Vietnam","Indonesia","Malaysia","Cambodia","Laos"],"iso_codes":[764,704,360,458,116,418],"range_note":null},{"id":137,"family":"Elapidae","scientific_name":"Bungarus caeruleus","common_name":"Indian krait","countries":["India","Pakistan","Sri Lanka","Bangladesh"],"iso_codes":[356,586,144,50],"range_note":null},{"id":138,"family":"Elapidae","scientific_name":"Bungarus fasciatus","common_name":"Banded krait","countries":["India","China","Myanmar","Thailand","Vietnam","Laos"],"iso_codes":[356,156,104,764,704,418],"range_note":null},{"id":139,"family":"Elapidae","scientific_name":"Bungarus flaviceps","common_name":"Red-headed krait","countries":["Malaysia","Indonesia","Thailand","Brunei"],"iso_codes":[458,360,764,96],"range_note":null},{"id":140,"family":"Elapidae","scientific_name":"Bungarus multicinctus","common_name":"Many-banded krait","countries":["China","Taiwan","Vietnam","Laos","Myanmar"],"iso_codes":[156,158,704,418,104],"range_note":null},{"id":141,"family":"Elapidae","scientific_name":"Bungarus niger","common_name":"Black krait","countries":["India","Nepal","Bangladesh","Bhutan","Myanmar"],"iso_codes":[356,524,50,64,104],"range_note":null},{"id":142,"family":"Elapidae","scientific_name":"Bungarus sindanus","common_name":"Sind krait","countries":["Pakistan","India"],"iso_codes":[586,356],"range_note":null},{"id":143,"family":"Elapidae","scientific_name":"Bungarus walli","common_name":"Wall's sindkrait","countries":["India","Nepal"],"iso_codes":[356,524],"range_note":null},{"id":144,"family":"Elapidae","scientific_name":"Calliophis bivirgata","common_name":"Blue Malaysian coral snake","countries":["Malaysia","Indonesia","Thailand","Singapore","Brunei"],"iso_codes":[458,360,764,702,96],"range_note":null},{"id":145,"family":"Elapidae","scientific_name":"Calliophis intestinalis","common_name":"Striped Malaysian coral snake","countries":["Malaysia","Indonesia","Thailand","Singapore"],"iso_codes":[458,360,764,702],"range_note":null},{"id":146,"family":"Elapidae","scientific_name":"Demansia vestigiata","common_name":"Lesser black whip snake","countries":["Australia","Papua New Guinea"],"iso_codes":[36,598],"range_note":null},{"id":147,"family":"Elapidae","scientific_name":"Dendroaspis angusticeps","common_name":"Eastern green mamba","countries":["Kenya","Tanzania","Mozambique","South Africa","Malawi"],"iso_codes":[404,834,508,710,454],"range_note":null},{"id":148,"family":"Elapidae","scientific_name":"Dendroaspis jamesoni jamesoni","common_name":"Jameson's mamba","countries":["Nigeria","Cameroon","Dem. Rep. Congo","Congo"],"iso_codes":[566,120,180,178],"range_note":null},{"id":149,"family":"Elapidae","scientific_name":"Dendroaspis jamesoni kaimosae","common_name":"Eastern Jameson's mamba","countries":["Uganda","Kenya"],"iso_codes":[800,404],"range_note":null},{"id":150,"family":"Elapidae","scientific_name":"Dendroaspis polylepis polylepis","common_name":"Black mamba","countries":["Kenya","South Africa","Dem. Rep. Congo","Tanzania"],"iso_codes":[404,710,180,834],"range_note":null},{"id":151,"family":"Elapidae","scientific_name":"Dendroaspis viridis","common_name":"Western green mamba","countries":["Senegal","Guinea","C\u00f4te d'Ivoire","Ghana","Nigeria"],"iso_codes":[686,324,384,288,566],"range_note":null},{"id":152,"family":"Elapidae","scientific_name":"Drysdalia coronoides","common_name":"White-lipped snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":153,"family":"Elapidae","scientific_name":"Hemachatus haemachatus","common_name":"Rinkhals","countries":["South Africa","Zimbabwe","Eswatini","Lesotho"],"iso_codes":[710,716,748,426],"range_note":null},{"id":154,"family":"Elapidae","scientific_name":"Hoplocephalus stephensii","common_name":"Stephens's banded snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":155,"family":"Elapidae","scientific_name":"Hydrophis cyanocinctus","common_name":"Asian annulated sea snake","countries":["India","China"],"iso_codes":[356,156],"range_note":null},{"id":156,"family":"Elapidae","scientific_name":"Hydrophis hardwickii","common_name":"Hardwick's spine-bellied sea snake","countries":["India","China"],"iso_codes":[356,156],"range_note":null},{"id":157,"family":"Elapidae","scientific_name":"Hydrophis lapemoides","common_name":"Persian gulf sea snake","countries":["India"],"iso_codes":[356],"range_note":null},{"id":158,"family":"Elapidae","scientific_name":"Hydrophis ornatus","common_name":"Ornate reef sea snake","countries":["India","Australia"],"iso_codes":[356,36],"range_note":null},{"id":159,"family":"Elapidae","scientific_name":"Hydrophis peronii","common_name":"Spiny-headed sea snake","countries":["Australia","Indonesia","Malaysia"],"iso_codes":[36,360,458],"range_note":null},{"id":160,"family":"Elapidae","scientific_name":"Hydrophis platurus","common_name":"Yellow-bellied sea snake","countries":["Mexico","Ecuador","Kenya","Tanzania","Somalia","India","Thailand","Indonesia","Philippines","Australia"],"iso_codes":[484,218,404,834,706,356,764,360,608,36],"range_note":"Pan-tropical"},{"id":161,"family":"Elapidae","scientific_name":"Hydrophis schistosus","common_name":"Beaked sea snake","countries":["India","Australia"],"iso_codes":[356,36],"range_note":null},{"id":162,"family":"Elapidae","scientific_name":"Hydrophis stokesii","common_name":"Stokes's sea snake","countries":["Australia","Indonesia","Malaysia","Thailand"],"iso_codes":[36,360,458,764],"range_note":null},{"id":163,"family":"Elapidae","scientific_name":"Hydrophis torquatus","common_name":"West Coast black-headed sea snake","countries":["Malaysia","Indonesia","Australia"],"iso_codes":[458,360,36],"range_note":null},{"id":164,"family":"Elapidae","scientific_name":"Laticauda colubrina","common_name":"Yellow-lipped sea krait","countries":["Philippines","Indonesia","Malaysia","Solomon Islands","Fiji"],"iso_codes":[608,360,458,90,242],"range_note":null},{"id":165,"family":"Elapidae","scientific_name":"Laticauda crockeri","common_name":"Crocker's sea snake","countries":["Solomon Islands"],"iso_codes":[90],"range_note":null},{"id":166,"family":"Elapidae","scientific_name":"Laticauda laticaudata","common_name":"Blue-ringed sea krait","countries":["Indonesia","Philippines","Japan"],"iso_codes":[360,608,392],"range_note":null},{"id":167,"family":"Elapidae","scientific_name":"Laticauda semifasciata","common_name":"Black-banded sea krait","countries":["Japan","Taiwan","Philippines"],"iso_codes":[392,158,608],"range_note":null},{"id":168,"family":"Elapidae","scientific_name":"Micropechis ikaheca","common_name":"New Guinean small-eyed snake","countries":["Papua New Guinea","Indonesia"],"iso_codes":[598,360],"range_note":null},{"id":169,"family":"Elapidae","scientific_name":"Micrurus altirostris","common_name":"Uruguayan coral snake","countries":["Uruguay","Brazil"],"iso_codes":[858,76],"range_note":null},{"id":170,"family":"Elapidae","scientific_name":"Micrurus clarki","common_name":"Clark's coral snake","countries":["Colombia","Panama","Costa Rica"],"iso_codes":[170,591,188],"range_note":null},{"id":171,"family":"Elapidae","scientific_name":"Micrurus corallinus","common_name":"Brazilian coral snake","countries":["Brazil","Argentina","Paraguay"],"iso_codes":[76,32,600],"range_note":null},{"id":172,"family":"Elapidae","scientific_name":"Micrurus dumerilii","common_name":"Coral snake","countries":["Colombia","Ecuador","Panama","Venezuela"],"iso_codes":[170,218,591,862],"range_note":null},{"id":173,"family":"Elapidae","scientific_name":"Micrurus frontalis","common_name":"Coral snake","countries":["Brazil","Argentina","Paraguay","Bolivia"],"iso_codes":[76,32,600,68],"range_note":null},{"id":174,"family":"Elapidae","scientific_name":"Micrurus fulvius","common_name":"Eastern coral snake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":175,"family":"Elapidae","scientific_name":"Micrurus laticollaris","common_name":"Balsas coral snake","countries":["Mexico"],"iso_codes":[484],"range_note":null},{"id":176,"family":"Elapidae","scientific_name":"Micrurus lemniscatus","common_name":"South American coral snake","countries":["Brazil","Venezuela","Guyana","Bolivia"],"iso_codes":[76,862,328,68],"range_note":null},{"id":177,"family":"Elapidae","scientific_name":"Micrurus mipartitus","common_name":"Red-tailed coral snake","countries":["Colombia","Panama","Venezuela","Ecuador"],"iso_codes":[170,591,862,218],"range_note":null},{"id":178,"family":"Elapidae","scientific_name":"Micrurus nigrocinctus","common_name":"Central American coral snake","countries":["Mexico","Guatemala","Belize","Honduras","Nicaragua","Costa Rica","Panama"],"iso_codes":[484,320,84,340,558,188,591],"range_note":null},{"id":179,"family":"Elapidae","scientific_name":"Micrurus pyrrhocryptus","common_name":"Coral snake","countries":["Argentina","Bolivia","Paraguay","Brazil"],"iso_codes":[32,68,600,76],"range_note":null},{"id":180,"family":"Elapidae","scientific_name":"Micrurus surinamensis","common_name":"Surinam coral snake","countries":["Brazil","Suriname","Venezuela","Guyana","Peru","Ecuador"],"iso_codes":[76,740,862,328,604,218],"range_note":null},{"id":181,"family":"Elapidae","scientific_name":"Micrurus tener microgalbineus","common_name":"Spotted coral snake","countries":["Mexico"],"iso_codes":[484],"range_note":null},{"id":182,"family":"Elapidae","scientific_name":"Micrurus tener tener","common_name":"Texas coral snake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":183,"family":"Elapidae","scientific_name":"Micrurus tschudii","common_name":"Desert coral snake","countries":["Peru","Ecuador"],"iso_codes":[604,218],"range_note":null},{"id":184,"family":"Elapidae","scientific_name":"Naja anchietae","common_name":"Anchieta's cobra","countries":["Angola","Zambia","Dem. Rep. Congo","Namibia"],"iso_codes":[24,894,180,516],"range_note":null},{"id":185,"family":"Elapidae","scientific_name":"Naja annulata annulata","common_name":"Banded water cobra","countries":["Dem. Rep. Congo","Congo","Angola"],"iso_codes":[180,178,24],"range_note":null},{"id":186,"family":"Elapidae","scientific_name":"Naja annulifera","common_name":"Banded Egyptian cobra","countries":["South Africa","Zimbabwe","Mozambique","Botswana"],"iso_codes":[710,716,508,72],"range_note":null},{"id":187,"family":"Elapidae","scientific_name":"Naja atra","common_name":"Chinese cobra","countries":["China","Taiwan","Vietnam","Laos"],"iso_codes":[156,158,704,418],"range_note":null},{"id":188,"family":"Elapidae","scientific_name":"Naja christyi","common_name":"Christy's water cobra","countries":["Dem. Rep. Congo"],"iso_codes":[180],"range_note":null},{"id":189,"family":"Elapidae","scientific_name":"Naja haje haje","common_name":"Egyptian cobra","countries":["Egypt"],"iso_codes":[818],"range_note":null},{"id":190,"family":"Elapidae","scientific_name":"Naja kaouthia","common_name":"Monocled cobra","countries":["India","Bangladesh","Myanmar","Thailand","China","Vietnam"],"iso_codes":[356,50,104,764,156,704],"range_note":null},{"id":191,"family":"Elapidae","scientific_name":"Naja melanoleuca","common_name":"Forest cobra","countries":["Nigeria","Cameroon","Dem. Rep. Congo","Ghana"],"iso_codes":[566,120,180,288],"range_note":null},{"id":192,"family":"Elapidae","scientific_name":"Naja mossambica","common_name":"Mozambique spitting cobra","countries":["Mozambique","South Africa","Zimbabwe","Tanzania","Malawi"],"iso_codes":[508,710,716,834,454],"range_note":null},{"id":193,"family":"Elapidae","scientific_name":"Naja naja","common_name":"Indian cobra","countries":["India","Pakistan","Sri Lanka","Bangladesh","Nepal"],"iso_codes":[356,586,144,50,524],"range_note":null},{"id":194,"family":"Elapidae","scientific_name":"Naja nigricollis","common_name":"Black-necked spitting cobra","countries":["Nigeria","Senegal","Kenya","Chad"],"iso_codes":[566,686,404,148],"range_note":null},{"id":195,"family":"Elapidae","scientific_name":"Naja nivea","common_name":"Cape cobra","countries":["South Africa","Namibia","Botswana"],"iso_codes":[710,516,72],"range_note":null},{"id":196,"family":"Elapidae","scientific_name":"Naja oxiana","common_name":"Central Asian cobra","countries":["Iran","Afghanistan","Pakistan","Turkmenistan","Uzbekistan","Tajikistan"],"iso_codes":[364,4,586,795,860,762],"range_note":null},{"id":197,"family":"Elapidae","scientific_name":"Naja pallida","common_name":"Red spitting cobra","countries":["Kenya","Ethiopia","Somalia","Tanzania","Sudan"],"iso_codes":[404,231,706,834,729],"range_note":null},{"id":198,"family":"Elapidae","scientific_name":"Naja philippinensis","common_name":"Philippine cobra","countries":["Philippines"],"iso_codes":[608],"range_note":null},{"id":199,"family":"Elapidae","scientific_name":"Naja sagittifera","common_name":"Andaman cobra","countries":["India"],"iso_codes":[356],"range_note":"Andaman Islands"},{"id":200,"family":"Elapidae","scientific_name":"Naja samarensis","common_name":"Peters' cobra","countries":["Philippines"],"iso_codes":[608],"range_note":null},{"id":201,"family":"Elapidae","scientific_name":"Naja sputatrix","common_name":"Malayan spitting cobra","countries":["Indonesia"],"iso_codes":[360],"range_note":"Java, Bali"},{"id":202,"family":"Elapidae","scientific_name":"Naja sumatrana","common_name":"Equatorial spitting cobra","countries":["Indonesia","Malaysia","Thailand","Philippines"],"iso_codes":[360,458,764,608],"range_note":null},{"id":203,"family":"Elapidae","scientific_name":"Notechis scutatus","common_name":"Mainland tiger snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":204,"family":"Elapidae","scientific_name":"Notechis scutatus niger","common_name":"Peninsula tiger snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":205,"family":"Elapidae","scientific_name":"Notechis scutatus scutatus","common_name":"Mainland tiger snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":206,"family":"Elapidae","scientific_name":"Ophiophagus hannah","common_name":"King cobra","countries":["India","China","Indonesia","Philippines"],"iso_codes":[356,156,360,608],"range_note":null},{"id":207,"family":"Elapidae","scientific_name":"Oxyuranus microlepidotus","common_name":"Inland taipan","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":208,"family":"Elapidae","scientific_name":"Oxyuranus scutellatus","common_name":"Coastal taipan","countries":["Australia","Papua New Guinea"],"iso_codes":[36,598],"range_note":null},{"id":209,"family":"Elapidae","scientific_name":"Oxyuranus scutellatus canni","common_name":"Papuan taipan","countries":["Papua New Guinea"],"iso_codes":[598],"range_note":null},{"id":210,"family":"Elapidae","scientific_name":"Oxyuranus scutellatus scutellatus","common_name":"Australian taipan","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":211,"family":"Elapidae","scientific_name":"Pseudechis australis","common_name":"Mulga snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":212,"family":"Elapidae","scientific_name":"Pseudechis colletti","common_name":"Collett's snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":213,"family":"Elapidae","scientific_name":"Pseudechis papuanus","common_name":"Papuan black snake","countries":["Papua New Guinea"],"iso_codes":[598],"range_note":null},{"id":214,"family":"Elapidae","scientific_name":"Pseudechis porphyriacus","common_name":"Red-bellied black snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":215,"family":"Elapidae","scientific_name":"Pseudechis rossignolii","common_name":"Papuan pygmy mulga snake","countries":["Papua New Guinea"],"iso_codes":[598],"range_note":null},{"id":216,"family":"Elapidae","scientific_name":"Pseudonaja textilis","common_name":"Eastern brown snake","countries":["Australia","Papua New Guinea"],"iso_codes":[36,598],"range_note":null},{"id":217,"family":"Elapidae","scientific_name":"Pseudonaja textilis textilis","common_name":"Eastern brown snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":218,"family":"Elapidae","scientific_name":"Tropidechis carinatus","common_name":"Australian rough-scaled snake","countries":["Australia"],"iso_codes":[36],"range_note":null},{"id":219,"family":"Elapidae","scientific_name":"Walterinnesia aegyptia","common_name":"Desert black snake","countries":["Egypt","Israel","Jordan","Saudi Arabia","Iraq"],"iso_codes":[818,376,400,682,368],"range_note":null},{"id":220,"family":"Colubridae","scientific_name":"Dispholidus typus","common_name":"Boomslang","countries":["South Africa","Kenya","Nigeria"],"iso_codes":[710,404,566],"range_note":null},{"id":221,"family":"Colubridae","scientific_name":"Oxybelis fulgidus","common_name":"Green vine snake","countries":["Mexico","Brazil","Colombia","Venezuela"],"iso_codes":[484,76,170,862],"range_note":null},{"id":222,"family":"Colubridae","scientific_name":"Pantherophis guttatus","common_name":"Corn snake","countries":["United States of America"],"iso_codes":[840],"range_note":null},{"id":223,"family":"Colubridae","scientific_name":"Spilotes sulphureus","common_name":"Amazon puffing snake","countries":["Brazil","Peru","Ecuador","Colombia","Guyana","Suriname"],"iso_codes":[76,604,218,170,328,740],"range_note":null},{"id":224,"family":"Colubridae","scientific_name":"Telescopus dhara","common_name":"Egyptian catsnake","countries":["Egypt","Israel","Saudi Arabia"],"iso_codes":[818,376,682],"range_note":null},{"id":225,"family":"Colubridae","scientific_name":"Thamnophis sirtalis","common_name":"Common garter snake","countries":["United States of America","Canada","Mexico"],"iso_codes":[840,124,484],"range_note":null},{"id":226,"family":"Colubridae","scientific_name":"Thrasops jacksonii","common_name":"Jackson's black tree snake","countries":["Uganda","Kenya","Dem. Rep. Congo","Cameroon"],"iso_codes":[800,404,180,120],"range_note":null},{"id":227,"family":"Colubridae","scientific_name":"Trimorphodon biscutatus","common_name":"Western lyre snake","countries":["Mexico","United States of America"],"iso_codes":[484,840],"range_note":null},{"id":228,"family":"Colubridae","scientific_name":"Trimorphodon lambda","common_name":"Sonoran lyre snake","countries":["United States of America","Mexico"],"iso_codes":[840,484],"range_note":null},{"id":229,"family":"Lamprophiidae","scientific_name":"Leioheterodon madagascariensis","common_name":"Malagasy giant hognose snake","countries":["Madagascar"],"iso_codes":[450],"range_note":null},{"id":230,"family":"Lamprophiidae","scientific_name":"Psammophis mossambicus","common_name":"Olive grass snake","countries":["Mozambique","South Africa","Kenya","Tanzania"],"iso_codes":[508,710,404,834],"range_note":null},{"id":231,"family":"Homalopsidae","scientific_name":"Cerberus rynchops","common_name":"Dog-faced water snake","countries":["India","Australia"],"iso_codes":[356,36],"range_note":"northern coasts"},{"id":232,"family":"Homalopsidae","scientific_name":"Pseudoferania polylepis","common_name":"Macleay's water snake","countries":["Malaysia","Indonesia","Philippines"],"iso_codes":[458,360,608],"range_note":null},{"id":233,"family":"LAAO","scientific_name":"Borikenophis portoricensis","common_name":"Puerto Rican racer","countries":["Puerto Rico","U.S. Virgin Islands"],"iso_codes":[630,850],"range_note":null},{"id":234,"family":"LAAO","scientific_name":"Erythrolamprus poecilogyrus","common_name":"Water snake","countries":["Brazil","Argentina","Uruguay","Paraguay","Bolivia"],"iso_codes":[76,32,858,600,68],"range_note":null},{"id":235,"family":"LAAO","scientific_name":"Philodryas olfersii","common_name":"Lichtenstein's green racer","countries":["Brazil","Argentina","Paraguay","Uruguay","Bolivia"],"iso_codes":[76,32,600,858,68],"range_note":null},{"id":236,"family":"LAAO","scientific_name":"Philodryas patagoniensis","common_name":"Ringless green snake","countries":["Argentina","Brazil","Paraguay","Uruguay","Bolivia"],"iso_codes":[32,76,600,858,68],"range_note":null}],"countries":{"484":{"iso":484,"name":"Mexico","species_ids":[0,13,18,42,48,49,57,60,61,62,63,64,65,66,67,95,96,97,100,111,160,175,178,181,182,221,225,227,228],"total":29,"family_counts":{"Viperidae":20,"Elapidae":5,"Colubridae":4}},"84":{"iso":84,"name":"Belize","species_ids":[0,13,18,66,67,100,178],"total":7,"family_counts":{"Viperidae":6,"Elapidae":1}},"320":{"iso":320,"name":"Guatemala","species_ids":[0,13,18,42,66,67,96,100,101,178],"total":10,"family_counts":{"Viperidae":9,"Elapidae":1}},"340":{"iso":340,"name":"Honduras","species_ids":[0,13,18,42,66,91,100,101,178],"total":9,"family_counts":{"Viperidae":8,"Elapidae":1}},"222":{"iso":222,"name":"El Salvador","species_ids":[0,18,42,66,101],"total":5,"family_counts":{"Viperidae":5}},"558":{"iso":558,"name":"Nicaragua","species_ids":[0,13,18,42,66,91,100,101,178],"total":9,"family_counts":{"Viperidae":8,"Elapidae":1}},"188":{"iso":188,"name":"Costa Rica","species_ids":[0,11,12,13,18,42,43,66,91,100,101,170,178],"total":13,"family_counts":{"Viperidae":11,"Elapidae":2}},"840":{"iso":840,"name":"United States of America","species_ids":[1,2,3,4,5,47,48,50,51,56,57,58,59,60,61,64,65,69,111,112,113,114,174,182,222,225,227,228],"total":28,"family_counts":{"Viperidae":22,"Elapidae":2,"Colubridae":4}},"682":{"iso":682,"name":"Saudi Arabia","species_ids":[6,40,75,76,109,219,224],"total":7,"family_counts":{"Viperidae":5,"Elapidae":1,"Colubridae":1}},"887":{"iso":887,"name":"Yemen","species_ids":[6,76],"total":2,"family_counts":{"Viperidae":2}},"566":{"iso":566,"name":"Nigeria","species_ids":[6,9,10,79,148,151,191,194,220],"total":9,"family_counts":{"Viperidae":4,"Elapidae":4,"Colubridae":1}},"404":{"iso":404,"name":"Kenya","species_ids":[6,8,39,80,147,149,150,160,194,197,220,226,230],"total":13,"family_counts":{"Viperidae":4,"Elapidae":6,"Colubridae":2,"Lamprophiidae":1}},"710":{"iso":710,"name":"South Africa","species_ids":[6,7,8,39,131,132,147,150,153,186,192,195,220,230],"total":14,"family_counts":{"Viperidae":4,"Elapidae":8,"Colubridae":1,"Lamprophiidae":1}},"834":{"iso":834,"name":"Tanzania","species_ids":[6,8,39,102,147,150,160,192,197,230],"total":10,"family_counts":{"Viperidae":4,"Elapidae":5,"Lamprophiidae":1}},"516":{"iso":516,"name":"Namibia","species_ids":[7,131,184,195],"total":4,"family_counts":{"Viperidae":1,"Elapidae":3}},"72":{"iso":72,"name":"Botswana","species_ids":[7,186,195],"total":3,"family_counts":{"Viperidae":1,"Elapidae":2}},"24":{"iso":24,"name":"Angola","species_ids":[7,184,185],"total":3,"family_counts":{"Viperidae":1,"Elapidae":2}},"508":{"iso":508,"name":"Mozambique","species_ids":[8,39,102,132,147,186,192,230],"total":8,"family_counts":{"Viperidae":3,"Elapidae":4,"Lamprophiidae":1}},"454":{"iso":454,"name":"Malawi","species_ids":[8,102,147,192],"total":4,"family_counts":{"Viperidae":2,"Elapidae":2}},"716":{"iso":716,"name":"Zimbabwe","species_ids":[8,39,132,153,186,192],"total":6,"family_counts":{"Viperidae":2,"Elapidae":4}},"324":{"iso":324,"name":"Guinea","species_ids":[9,10,151],"total":3,"family_counts":{"Viperidae":2,"Elapidae":1}},"288":{"iso":288,"name":"Ghana","species_ids":[9,10,79,151,191],"total":5,"family_counts":{"Viperidae":3,"Elapidae":2}},"120":{"iso":120,"name":"Cameroon","species_ids":[9,79,148,191,226],"total":5,"family_counts":{"Viperidae":2,"Elapidae":2,"Colubridae":1}},"180":{"iso":180,"name":"Dem. Rep. Congo","species_ids":[9,148,150,184,185,188,191,226],"total":8,"family_counts":{"Viperidae":1,"Elapidae":6,"Colubridae":1}},"800":{"iso":800,"name":"Uganda","species_ids":[9,80,149,226],"total":4,"family_counts":{"Viperidae":2,"Elapidae":1,"Colubridae":1}},"694":{"iso":694,"name":"Sierra Leone","species_ids":[10],"total":1,"family_counts":{"Viperidae":1}},"430":{"iso":430,"name":"Liberia","species_ids":[10],"total":1,"family_counts":{"Viperidae":1}},"384":{"iso":384,"name":"C\u00f4te d'Ivoire","species_ids":[10,79,151],"total":3,"family_counts":{"Viperidae":2,"Elapidae":1}},"768":{"iso":768,"name":"Togo","species_ids":[10],"total":1,"family_counts":{"Viperidae":1}},"591":{"iso":591,"name":"Panama","species_ids":[11,12,13,18,43,88,91,100,170,172,177,178],"total":12,"family_counts":{"Viperidae":8,"Elapidae":4}},"170":{"iso":170,"name":"Colombia","species_ids":[13,15,18,19,21,22,52,88,100,170,172,177,221,223],"total":14,"family_counts":{"Viperidae":9,"Elapidae":3,"Colubridae":2}},"218":{"iso":218,"name":"Ecuador","species_ids":[13,15,18,19,21,22,88,160,172,177,180,183,223],"total":13,"family_counts":{"Viperidae":7,"Elapidae":5,"Colubridae":1}},"862":{"iso":862,"name":"Venezuela","species_ids":[13,15,18,19,52,53,54,68,89,172,176,177,180,221],"total":14,"family_counts":{"Viperidae":9,"Elapidae":4,"Colubridae":1}},"604":{"iso":604,"name":"Peru","species_ids":[14,15,19,20,21,22,36,89,180,183,223],"total":11,"family_counts":{"Viperidae":8,"Elapidae":2,"Colubridae":1}},"68":{"iso":68,"name":"Bolivia","species_ids":[14,16,19,21,22,24,32,33,55,173,176,179,234,235,236],"total":15,"family_counts":{"Viperidae":9,"Elapidae":3,"LAAO":3}},"76":{"iso":76,"name":"Brazil","species_ids":[15,16,19,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,37,53,54,55,89,90,169,171,173,176,179,180,221,223,234,235,236],"total":35,"family_counts":{"Viperidae":24,"Elapidae":6,"Colubridae":2,"LAAO":3}},"32":{"iso":32,"name":"Argentina","species_ids":[16,17,23,24,28,29,32,33,55,171,173,179,234,235,236],"total":15,"family_counts":{"Viperidae":9,"Elapidae":3,"LAAO":3}},"600":{"iso":600,"name":"Paraguay","species_ids":[16,23,24,28,29,32,33,55,171,173,179,234,235,236],"total":14,"family_counts":{"Viperidae":8,"Elapidae":3,"LAAO":3}},"858":{"iso":858,"name":"Uruguay","species_ids":[16,169,234,235,236],"total":5,"family_counts":{"Viperidae":1,"Elapidae":1,"LAAO":3}},"152":{"iso":152,"name":"Chile","species_ids":[17],"total":1,"family_counts":{"Viperidae":1}},"328":{"iso":328,"name":"Guyana","species_ids":[19,53,54,89,176,180,223],"total":7,"family_counts":{"Viperidae":4,"Elapidae":2,"Colubridae":1}},"740":{"iso":740,"name":"Suriname","species_ids":[19,53,89,180,223],"total":5,"family_counts":{"Viperidae":3,"Elapidae":1,"Colubridae":1}},"254":{"iso":254,"name":"French Guiana","species_ids":[19,53,89],"total":3,"family_counts":{"Viperidae":3}},"780":{"iso":780,"name":"Trinidad and Tobago","species_ids":[19],"total":1,"family_counts":{"Viperidae":1}},"764":{"iso":764,"name":"Thailand","species_ids":[38,72,98,115,117,119,136,138,139,144,145,160,162,190,202],"total":15,"family_counts":{"Viperidae":6,"Elapidae":9}},"116":{"iso":116,"name":"Cambodia","species_ids":[38,136],"total":2,"family_counts":{"Viperidae":1,"Elapidae":1}},"704":{"iso":704,"name":"Vietnam","species_ids":[38,73,98,105,107,115,118,136,138,140,187,190],"total":12,"family_counts":{"Viperidae":7,"Elapidae":5}},"418":{"iso":418,"name":"Laos","species_ids":[38,73,107,118,136,138,140,187],"total":8,"family_counts":{"Viperidae":4,"Elapidae":4}},"458":{"iso":458,"name":"Malaysia","species_ids":[38,44,46,117,119,136,139,144,145,159,162,163,164,202,232],"total":15,"family_counts":{"Viperidae":5,"Elapidae":9,"Homalopsidae":1}},"360":{"iso":360,"name":"Indonesia","species_ids":[38,44,46,72,117,119,136,139,144,145,159,160,162,163,164,166,168,201,202,206,232],"total":21,"family_counts":{"Viperidae":6,"Elapidae":14,"Homalopsidae":1}},"818":{"iso":818,"name":"Egypt","species_ids":[40,41,76,189,219,224],"total":6,"family_counts":{"Viperidae":3,"Elapidae":2,"Colubridae":1}},"434":{"iso":434,"name":"Libya","species_ids":[40,41],"total":2,"family_counts":{"Viperidae":2}},"12":{"iso":12,"name":"Algeria","species_ids":[40,41,93],"total":3,"family_counts":{"Viperidae":3}},"504":{"iso":504,"name":"Morocco","species_ids":[40,41],"total":2,"family_counts":{"Viperidae":2}},"788":{"iso":788,"name":"Tunisia","species_ids":[40,93],"total":2,"family_counts":{"Viperidae":2}},"376":{"iso":376,"name":"Israel","species_ids":[40,41,70,76,109,219,224],"total":7,"family_counts":{"Viperidae":5,"Elapidae":1,"Colubridae":1}},"96":{"iso":96,"name":"Brunei","species_ids":[44,46,139,144],"total":4,"family_counts":{"Viperidae":2,"Elapidae":2}},"356":{"iso":356,"name":"India","species_ids":[45,71,74,75,98,105,115,117,137,138,141,142,143,155,156,157,158,160,161,190,193,199,206,231],"total":24,"family_counts":{"Viperidae":8,"Elapidae":15,"Homalopsidae":1}},"144":{"iso":144,"name":"Sri Lanka","species_ids":[45,71,74,137,193],"total":5,"family_counts":{"Viperidae":3,"Elapidae":2}},"124":{"iso":124,"name":"Canada","species_ids":[69,225],"total":2,"family_counts":{"Viperidae":1,"Colubridae":1}},"422":{"iso":422,"name":"Lebanon","species_ids":[70,94],"total":2,"family_counts":{"Viperidae":2}},"400":{"iso":400,"name":"Jordan","species_ids":[70,76,109,219],"total":4,"family_counts":{"Viperidae":3,"Elapidae":1}},"760":{"iso":760,"name":"Syria","species_ids":[70,94],"total":2,"family_counts":{"Viperidae":2}},"586":{"iso":586,"name":"Pakistan","species_ids":[71,74,75,81,110,137,142,193,196],"total":9,"family_counts":{"Viperidae":5,"Elapidae":4}},"50":{"iso":50,"name":"Bangladesh","species_ids":[71,115,117,137,141,190,193],"total":7,"family_counts":{"Viperidae":3,"Elapidae":4}},"104":{"iso":104,"name":"Myanmar","species_ids":[71,72,98,105,107,115,117,138,140,141,190],"total":11,"family_counts":{"Viperidae":7,"Elapidae":4}},"524":{"iso":524,"name":"Nepal","species_ids":[71,98,105,141,143,193],"total":6,"family_counts":{"Viperidae":3,"Elapidae":3}},"156":{"iso":156,"name":"China","species_ids":[72,73,83,84,85,86,87,98,105,106,107,115,118,124,138,140,155,156,187,190,206],"total":21,"family_counts":{"Viperidae":14,"Elapidae":7}},"158":{"iso":158,"name":"Taiwan","species_ids":[72,73,98,107,116,118,140,167,187],"total":9,"family_counts":{"Viperidae":6,"Elapidae":3}},"4":{"iso":4,"name":"Afghanistan","species_ids":[74,75,78,81,196],"total":5,"family_counts":{"Viperidae":4,"Elapidae":1}},"364":{"iso":364,"name":"Iran","species_ids":[74,75,78,81,92,110,196],"total":7,"family_counts":{"Viperidae":6,"Elapidae":1}},"784":{"iso":784,"name":"United Arab Emirates","species_ids":[75],"total":1,"family_counts":{"Viperidae":1}},"512":{"iso":512,"name":"Oman","species_ids":[75,76],"total":2,"family_counts":{"Viperidae":2}},"466":{"iso":466,"name":"Mali","species_ids":[77,79],"total":2,"family_counts":{"Viperidae":2}},"478":{"iso":478,"name":"Mauritania","species_ids":[77],"total":1,"family_counts":{"Viperidae":1}},"562":{"iso":562,"name":"Niger","species_ids":[77],"total":1,"family_counts":{"Viperidae":1}},"686":{"iso":686,"name":"Senegal","species_ids":[77,151,194],"total":3,"family_counts":{"Viperidae":1,"Elapidae":2}},"854":{"iso":854,"name":"Burkina Faso","species_ids":[77,79],"total":2,"family_counts":{"Viperidae":2}},"795":{"iso":795,"name":"Turkmenistan","species_ids":[78,196],"total":2,"family_counts":{"Viperidae":1,"Elapidae":1}},"860":{"iso":860,"name":"Uzbekistan","species_ids":[78,196],"total":2,"family_counts":{"Viperidae":1,"Elapidae":1}},"762":{"iso":762,"name":"Tajikistan","species_ids":[78,196],"total":2,"family_counts":{"Viperidae":1,"Elapidae":1}},"392":{"iso":392,"name":"Japan","species_ids":[82,99,103,104,108,166,167],"total":7,"family_counts":{"Viperidae":5,"Elapidae":2}},"410":{"iso":410,"name":"South Korea","species_ids":[83,87,124],"total":3,"family_counts":{"Viperidae":3}},"496":{"iso":496,"name":"Mongolia","species_ids":[84,85,124],"total":3,"family_counts":{"Viperidae":3}},"643":{"iso":643,"name":"Russia","species_ids":[84,85,87,124,125,126,127],"total":7,"family_counts":{"Viperidae":7}},"398":{"iso":398,"name":"Kazakhstan","species_ids":[84,85,124,127],"total":4,"family_counts":{"Viperidae":4}},"408":{"iso":408,"name":"North Korea","species_ids":[87,124],"total":2,"family_counts":{"Viperidae":2}},"51":{"iso":51,"name":"Armenia","species_ids":[92],"total":1,"family_counts":{"Viperidae":1}},"31":{"iso":31,"name":"Azerbaijan","species_ids":[92],"total":1,"family_counts":{"Viperidae":1}},"792":{"iso":792,"name":"Turkey","species_ids":[92,94,121],"total":3,"family_counts":{"Viperidae":3}},"196":{"iso":196,"name":"Cyprus","species_ids":[94],"total":1,"family_counts":{"Viperidae":1}},"894":{"iso":894,"name":"Zambia","species_ids":[102,184],"total":2,"family_counts":{"Viperidae":1,"Elapidae":1}},"368":{"iso":368,"name":"Iraq","species_ids":[109,110,219],"total":3,"family_counts":{"Viperidae":2,"Elapidae":1}},"608":{"iso":608,"name":"Philippines","species_ids":[119,160,164,166,167,198,200,202,206,232],"total":10,"family_counts":{"Viperidae":1,"Elapidae":8,"Homalopsidae":1}},"380":{"iso":380,"name":"Italy","species_ids":[120,122],"total":2,"family_counts":{"Viperidae":2}},"705":{"iso":705,"name":"Slovenia","species_ids":[120],"total":1,"family_counts":{"Viperidae":1}},"40":{"iso":40,"name":"Austria","species_ids":[120],"total":1,"family_counts":{"Viperidae":1}},"191":{"iso":191,"name":"Croatia","species_ids":[120],"total":1,"family_counts":{"Viperidae":1}},"300":{"iso":300,"name":"Greece","species_ids":[121],"total":1,"family_counts":{"Viperidae":1}},"807":{"iso":807,"name":"North Macedonia","species_ids":[121],"total":1,"family_counts":{"Viperidae":1}},"100":{"iso":100,"name":"Bulgaria","species_ids":[121],"total":1,"family_counts":{"Viperidae":1}},"250":{"iso":250,"name":"France","species_ids":[122,123,124,125],"total":4,"family_counts":{"Viperidae":4}},"756":{"iso":756,"name":"Switzerland","species_ids":[122],"total":1,"family_counts":{"Viperidae":1}},"826":{"iso":826,"name":"United Kingdom","species_ids":[124,125],"total":2,"family_counts":{"Viperidae":2}},"276":{"iso":276,"name":"Germany","species_ids":[124,125],"total":2,"family_counts":{"Viperidae":2}},"616":{"iso":616,"name":"Poland","species_ids":[124,125],"total":2,"family_counts":{"Viperidae":2}},"752":{"iso":752,"name":"Sweden","species_ids":[124,125],"total":2,"family_counts":{"Viperidae":2}},"804":{"iso":804,"name":"Ukraine","species_ids":[126,127],"total":2,"family_counts":{"Viperidae":2}},"36":{"iso":36,"name":"Australia","species_ids":[128,129,130,133,134,135,146,152,154,158,159,160,161,162,163,203,204,205,207,208,210,211,212,214,216,217,218,231],"total":28,"family_counts":{"Elapidae":27,"Homalopsidae":1}},"64":{"iso":64,"name":"Bhutan","species_ids":[141],"total":1,"family_counts":{"Elapidae":1}},"702":{"iso":702,"name":"Singapore","species_ids":[144,145],"total":2,"family_counts":{"Elapidae":2}},"598":{"iso":598,"name":"Papua New Guinea","species_ids":[146,168,208,209,213,215,216],"total":7,"family_counts":{"Elapidae":7}},"178":{"iso":178,"name":"Congo","species_ids":[148,185],"total":2,"family_counts":{"Elapidae":2}},"748":{"iso":748,"name":"Eswatini","species_ids":[153],"total":1,"family_counts":{"Elapidae":1}},"426":{"iso":426,"name":"Lesotho","species_ids":[153],"total":1,"family_counts":{"Elapidae":1}},"706":{"iso":706,"name":"Somalia","species_ids":[160,197],"total":2,"family_counts":{"Elapidae":2}},"90":{"iso":90,"name":"Solomon Islands","species_ids":[164,165],"total":2,"family_counts":{"Elapidae":2}},"242":{"iso":242,"name":"Fiji","species_ids":[164],"total":1,"family_counts":{"Elapidae":1}},"148":{"iso":148,"name":"Chad","species_ids":[194],"total":1,"family_counts":{"Elapidae":1}},"231":{"iso":231,"name":"Ethiopia","species_ids":[197],"total":1,"family_counts":{"Elapidae":1}},"729":{"iso":729,"name":"Sudan","species_ids":[197],"total":1,"family_counts":{"Elapidae":1}},"450":{"iso":450,"name":"Madagascar","species_ids":[229],"total":1,"family_counts":{"Lamprophiidae":1}},"630":{"iso":630,"name":"Puerto Rico","species_ids":[233],"total":1,"family_counts":{"LAAO":1}},"850":{"iso":850,"name":"U.S. Virgin Islands","species_ids":[233],"total":1,"family_counts":{"LAAO":1}}}};

/* ─── Script loader ─────────────────────────────────────────────────────────── */
function loadScripts(): Promise<void> {
  if ((window as any).__atlasReady) return Promise.resolve();
  return new Promise((resolve, reject) => {
    const d3s = document.createElement('script');
    d3s.src = 'https://cdn.jsdelivr.net/npm/d3@7/dist/d3.min.js';
    d3s.onload = () => {
      const ts = document.createElement('script');
      ts.src = 'https://cdn.jsdelivr.net/npm/topojson-client@3/dist/topojson-client.min.js';
      ts.onload = () => { (window as any).__atlasReady = true; resolve(); };
      ts.onerror = reject;
      document.head.appendChild(ts);
    };
    d3s.onerror = reject;
    document.head.appendChild(d3s);
  });
}

/* ─── React shell ───────────────────────────────────────────────────────────── */
export default function DistributionAtlas() {
  const rootRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    let cancelled = false;
    loadScripts().then(() => {
      if (!cancelled && rootRef.current) initAtlas(rootRef.current);
    });
    return () => { cancelled = true; };
  }, []);

  return (
    <div
      ref={rootRef}
      style={{ fontFamily: "'Inter', sans-serif", WebkitFontSmoothing: 'antialiased' }}
    />
  );
}

/* ─── Full atlas engine ─────────────────────────────────────────────────────── */
function initAtlas(root: HTMLElement) {
  const d3: any = (window as any).d3;
  const topojson: any = (window as any).topojson;
  const DATA: any = SNAKE_DATA;

  const FC: Record<string, string> = {};
  DATA.families.forEach((f: any) => { FC[f.name] = f.color; });

  /* ── build countries index from species data ── */
  if (!DATA.countries) {
    const ctry: Record<string, any> = {};
    DATA.species.forEach((sp: any) => {
      sp.iso_codes.forEach((iso: number, i: number) => {
        const key = String(iso);
        if (!ctry[key]) {
          ctry[key] = {
            iso,
            name: sp.countries[i] ?? String(iso),
            total: 0,
            species_ids: [],
            family_counts: {}
          };
        }
        if (!ctry[key].species_ids.includes(sp.id)) {
          ctry[key].species_ids.push(sp.id);
          ctry[key].total += 1;
          ctry[key].family_counts[sp.family] = (ctry[key].family_counts[sp.family] || 0) + 1;
        }
      });
    });
    DATA.countries = ctry;
  }

  /* ── inject styles ── */
  const styleEl = document.createElement('style');
  styleEl.textContent = `
    @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500;600&display=swap');

    .atl-page { background:#f0f2f5; min-height:100vh; color:#111827; }

    /* ── hero ── */
    .atl-hero {
      position:relative; background:#f0f2f5;
      padding:0 0 0 0; overflow:hidden;
    }
    .atl-hero-inner {
      display:grid; grid-template-columns:1fr 380px;
      gap:0; align-items:stretch;
      min-height:680px;
    }
    @media(max-width:960px){ .atl-hero-inner{ grid-template-columns:1fr; } }

    /* map panel */
    .atl-map-wrap {
      position:relative; background:#132840;
      overflow:hidden;
    }
    .atl-map-wrap svg { display:block; width:100%; height:100%; min-height:680px; }
    .atl-map-wrap svg.grab { cursor:grab; }
    .atl-map-wrap svg.grab:active { cursor:grabbing; }

    /* tooltip */
    .atl-tip {
      position:absolute; pointer-events:none; z-index:99;
      background:#ffffff; color:#111827; box-shadow:0 10px 25px -5px rgba(0,0,0,.5);
      padding:16px 20px; font-family:'Inter',sans-serif;
      transition:opacity .2s,transform .2s; opacity:0;
      border: 1px solid #e5e7eb;
    }
    .atl-tip.show { opacity:1; }
    .atl-tip .tn { font-size:12px; font-weight:800; letter-spacing:1px; color:#d97706; text-transform:uppercase; margin-bottom:4px; }
    .atl-tip .tv { font-size:36px; font-weight:800; line-height:1; letter-spacing:-1.5px; color:#111827; margin-bottom:2px; }
    .atl-tip .ts { font-size:13px; font-weight:600; color:#4b5563; font-family:'JetBrains Mono',monospace; }

    /* ambient glow behind globe */
    .atl-glow {
      position:absolute; inset:0; pointer-events:none; z-index:0;
      background:radial-gradient(ellipse 55% 50% at 48% 52%,
        rgba(30,58,95,0.45) 0%, transparent 70%);
      transition:background .6s;
    }

    /* star field */
    .atl-stars { position:absolute; inset:0; pointer-events:none; z-index:0; opacity:0; transition:opacity .6s; }
    .atl-stars.show { opacity:1; }

    .country-path { transition:fill .15s,opacity .15s,stroke-width .1s; cursor:pointer; }
    .country-path:hover { stroke:#d97706!important; stroke-width:1.4px!important; filter:brightness(1.25); }
    .country-path.dim { opacity:.18; }

    /* ── page topbar ── */
    .atl-topbar {
      display:flex; justify-content:space-between; align-items:center;
      padding:12px 28px;
      background:#ffffff;
      border-bottom:1px solid #e5e7eb;
    }
    .atl-topbar-left { display:flex; align-items:center; gap:6px; }
    .atl-breadcrumb { font-family:'JetBrains Mono',monospace; font-size:10px; font-weight:700; letter-spacing:.12em; text-transform:uppercase; color:#d97706; }
    .atl-sep { color:#d1d5db; font-size:12px; margin:0 4px; }
    .atl-page-title { font-size:13px; font-weight:600; color:#374151; }
    .atl-topbar-meta { font-family:'JetBrains Mono',monospace; font-size:11px; color:#9ca3af; }

    /* ── controls bar (mode + view toggle) ── */
    .atl-controls-bar {
      display:flex; justify-content:space-between; align-items:stretch;
      background:#ffffff;
      border-bottom:2px solid #e5e7eb;
    }
    .atl-modebar { display:flex; }
    .atl-modebar button {
      font-family:'JetBrains Mono',monospace; font-size:11px; font-weight:700;
      letter-spacing:.08em; text-transform:uppercase;
      padding:14px 22px; border:none; background:none; color:#6b7280;
      cursor:pointer; transition:all .18s; white-space:nowrap;
      border-bottom:2px solid transparent; margin-bottom:-2px;
    }
    .atl-modebar button.active { color:#d97706; border-bottom-color:#d97706; }
    .atl-modebar button:hover:not(.active) { color:#111827; background:#f9fafb; }
    .fam-row {
      display:flex; align-items:center; padding:10px 12px;
      border-bottom:1px solid rgba(255,255,255,.08);
      cursor:pointer; transition:all .2s; border-left:4px solid transparent;
    }
    .fam-row:hover { background:rgba(255,255,255,.08); transform:translateX(4px); }
    .fam-row.active { background:rgba(255,255,255,.15); border-left:4px solid var(--c); font-weight:700; }

    /* view toggle — right side of controls bar */
    .atl-controls-right { display:flex; align-items:center; padding:0 20px; }
    .atl-viewtog {
      display:flex; border:1px solid #d1d5db; overflow:hidden;
    }
    .atl-viewtog button {
      font-family:'JetBrains Mono',monospace; font-size:10px; font-weight:700;
      letter-spacing:.08em; text-transform:uppercase;
      padding:7px 16px; border:none; border-right:1px solid #d1d5db;
      background:#ffffff; color:#6b7280; cursor:pointer; transition:all .18s;
    }
    .atl-viewtog button:last-child { border-right:none; }
    .atl-viewtog button.active { background:#d97706; color:#fff; border-color:#d97706; }
    .atl-viewtog button:hover:not(.active) { background:#f3f4f6; color:#111827; }

    /* family chips — bottom of map */
    .atl-chips-bar {
      bottom:0; left:0; right:0;
      display:none; flex-wrap:wrap; gap:8px;
      padding:14px 18px;
      background:rgba(19,40,64,0.88);
      backdrop-filter:blur(12px);
      border-top:1px solid rgba(255,255,255,.1);
    }
    .atl-chips-bar.show { display:flex; }
    .atl-chip {
      display:inline-flex; align-items:center; gap:7px;
      font-family:'JetBrains Mono',monospace; font-size:10.5px; font-weight:600;
      letter-spacing:.04em; text-transform:uppercase;
      padding:7px 14px; border:1px solid rgba(255,255,255,.12);
      background:rgba(255,255,255,.04); color:rgba(180,200,230,.7);
      cursor:pointer; transition:all .18s;
    }
    .atl-chip .cdot { width:8px; height:8px; border-radius:50%; flex:none; }
    .atl-chip.active { color:#fff; border-color:rgba(217,119,6,.6); background:rgba(217,119,6,.2); }
    .atl-chip:hover { color:#fff; background:rgba(255,255,255,.08); }
    .atl-chip .cn { color:rgba(160,180,210,.5); margin-left:3px; }

    /* search box — above chips if in species mode */
    .atl-searchbar {
      bottom:0; left:0; right:0; display:none;
      padding:14px 18px;
      background:rgba(19,40,64,0.88);
      backdrop-filter:blur(12px);
      border-top:1px solid rgba(255,255,255,.1);
    }
    .atl-searchbar.show { display:block; }
    .atl-search-inner { position:relative; max-width:500px; }
    .atl-search-inner input {
      width:100%; box-sizing:border-box;
      font-family:'JetBrains Mono',monospace; font-size:13px;
      padding:11px 46px 11px 16px;
      background:rgba(255,255,255,.07); border:1px solid rgba(255,255,255,.15);
      color:#e8edf5; outline:none; transition:border-color .2s;
    }
    .atl-search-inner input::placeholder { color:rgba(160,180,210,.4); }
    .atl-search-inner input:focus { border-color:#d97706; background:rgba(255,255,255,.14); }
    .atl-search-inner .sicon {
      position:absolute; right:14px; top:50%; transform:translateY(-50%);
      color:rgba(160,180,210,.4); font-size:16px; pointer-events:none;
    }
    .atl-sres {
      position:absolute; bottom:calc(100% + 6px); left:0; right:0;
      background:#ffffff; border:1px solid #d1d5db;
      max-height:280px; overflow-y:auto; z-index:60;
      display:none; box-shadow:0 -20px 40px rgba(0,0,0,.15);
    }
    .atl-sres.show { display:block; }
    .atl-sres .ri {
      padding:10px 16px; cursor:pointer;
      border-bottom:1px solid #f3f4f6; color:#111827;
      display:flex; flex-direction:column; gap:2px;
    }
    .atl-sres .ri:hover { background:#fef3c7; }
    .atl-sres .ri .rs { font-family:'JetBrains Mono',monospace; font-style:italic; font-size:13px; }
    .atl-sres .ri .rc { font-size:11px; color:#6b7280; }
    .atl-sres .ri .rf { font-size:10px; color:#d97706; text-transform:uppercase; letter-spacing:.05em; font-weight:700; }

    /* legend — bottom-left of map (richness/family modes) */
    .atl-mapleg {
      bottom:70px; left:20px;
      padding:14px 18px; min-width:180px; z-index:5;
    }
    .atl-mapleg .lt { font-family:'JetBrains Mono',monospace; font-size:10px; letter-spacing:.1em; text-transform:uppercase; color:rgba(200,220,240,.6); margin-bottom:10px; font-weight:700; }
    .leg-grad { height:6px; background:linear-gradient(to right,#1a3455,#7A2E18,#B5502C); margin-bottom:6px; }
    .leg-lbls { display:flex; justify-content:space-between; font-family:'JetBrains Mono',monospace; font-size:10px; color:rgba(200,220,240,.5); }
    .leg-frow { display:flex; align-items:center; gap:8px; color:#e8edf5; font-size:12px; }
    .leg-frow .d { width:8px; height:8px; border-radius:50%; }
    .leg-spname { font-family:'JetBrains Mono',monospace; font-style:italic; font-size:13px; font-weight:600; color:#fff; margin-bottom:4px; }

    /* ── side panel ── */
    .atl-dragh {
      position:absolute; bottom:80px; right:20px; z-index:5;
      font-family:'JetBrains Mono',monospace; font-size:10px; letter-spacing:.04em;
      color:rgba(160,180,210,.55); padding:7px 12px;
      pointer-events:none; opacity:0; transition:opacity .3s;
    }
    .atl-dragh.show { opacity:1; }

    /* ── side panel ── */

    /* ── glass legend (still overlaid on map) ── */
    .atl-glass {
      position:absolute; z-index:10;
      background:rgba(19,40,64,0.82);
      backdrop-filter:blur(14px) saturate(1.4);
      border:1px solid rgba(255,255,255,.09);
    }
    .atl-side {
      background:#ffffff;
      border-left:1px solid #d1d5db;
      display:flex; flex-direction:column;
      min-height:680px; max-height:680px;
      overflow:hidden;
      color:#111827;
    }
    .atl-side-head {
      padding:24px 24px 18px;
      border-bottom:1px solid #e5e7eb;
      flex:none;
    }
    .atl-side-head .sh-label {
      font-family:'JetBrains Mono',monospace; font-size:10px; font-weight:700;
      letter-spacing:.12em; text-transform:uppercase;
      color:#d97706; margin-bottom:8px;
    }
    .atl-side-head h2 {
      font-size:20px; font-weight:700; color:#111827; margin:0 0 4px;
      letter-spacing:-.02em; line-height:1.2;
    }
    .atl-side-head .sh-meta {
      font-size:12px; color:#6b7280;
      font-family:'JetBrains Mono',monospace;
    }
    .atl-side-body { flex:1; overflow-y:auto; padding:16px 24px 24px; }
    .atl-side-body::-webkit-scrollbar { width:4px; }
    .atl-side-body::-webkit-scrollbar-track { background:transparent; }
    .atl-side-body::-webkit-scrollbar-thumb { background:#d1d5db; border-radius:2px; }

    .side-close {
      float:right; font-family:'JetBrains Mono',monospace; font-size:10px; font-weight:600;
      letter-spacing:.05em; color:#6b7280;
      background:none; border:1px solid #d1d5db; padding:4px 10px; cursor:pointer;
      margin-left:12px;
    }
    .side-close:hover { border-color:#d97706; color:#d97706; }

    .top-list { list-style:none; margin:0; padding:0; }
    .top-list li {
      display:flex; justify-content:space-between; align-items:center;
      padding:9px 0; border-bottom:1px solid #e5e7eb;
      font-size:13px; color:#111827; font-weight:500; cursor:pointer;
    }
    .top-list li:hover { color:#d97706; }
    .top-list li span { color:#d97706; font-weight:700; font-family:'JetBrains Mono',monospace; font-size:12px; }

    .fam-sec {
      font-family:'JetBrains Mono',monospace; font-size:10px; font-weight:700;
      letter-spacing:.1em; text-transform:uppercase;
      color:#9ca3af; margin:18px 0 8px;
      display:flex; align-items:center; gap:8px;
    }
    .fam-sec .fd { width:7px; height:7px; border-radius:50%; }
    .sp-entry {
      padding:9px 0 9px 12px;
      border-left:2px solid #e5e7eb;
      margin-bottom:7px;
    }
    .sp-entry .se-sci { font-family:'JetBrains Mono',monospace; font-style:italic; font-size:13px; font-weight:500; color:#111827; }
    .sp-entry .se-com { font-size:11px; color:#6b7280; margin-top:2px; }

    .range-note { font-size:11px; color:#9ca3af; font-style:italic; margin-top:12px; padding-top:10px; border-top:1px solid #e5e7eb; line-height:1.6; }
    .sp-terr { font-size:12px; color:#374151; padding:2px 0; }

    .hint-big { font-size:14px; color:#374151; line-height:1.7; }
    .hint-big strong { display:block; font-size:18px; color:#111827; font-weight:700; margin-bottom:8px; }

    /* ── stat strip below hero ── */
    .atl-stats {
      display:flex; gap:0;
      background:#ffffff;
      border-top:1px solid #e5e7eb;
      border-bottom:1px solid #e5e7eb;
    }
    .atl-stat {
      flex:1; padding:22px 28px; border-right:1px solid #e5e7eb;
      text-align:center;
    }
    .atl-stat:last-child { border-right:none; }
    .atl-stat .sv { font-size:36px; font-weight:800; color:#d97706; line-height:1; letter-spacing:-.03em; }
    .atl-stat .sl { font-family:'JetBrains Mono',monospace; font-size:10px; font-weight:600; letter-spacing:.1em; text-transform:uppercase; color:#6b7280; margin-top:5px; }

    /* ── analytics strip ── */
    .atl-analytics { padding:36px 28px 40px; background:#f0f2f5; }
    .atl-analytics-title {
      font-size:22px; font-weight:700; color:#111827; margin:0 0 4px; letter-spacing:-.02em;
    }
    .atl-analytics-sub { font-size:13px; color:#6b7280; margin-bottom:28px; }
    .atl-charts-grid { display:grid; grid-template-columns:1fr 1fr; gap:18px; }
    @media(max-width:780px){ .atl-charts-grid{ grid-template-columns:1fr; } }
    .chart-card {
      background:#ffffff; border:1px solid #e5e7eb;
      padding:22px 24px 24px;
    }
    .chart-card h3 {
      font-family:'JetBrains Mono',monospace; font-size:10px; text-transform:uppercase;
      letter-spacing:.1em; color:#6b7280; margin:0 0 18px; font-weight:700;
    }
    .bar-row {
      display:grid; grid-template-columns:130px 1fr 38px;
      align-items:center; gap:10px; margin-bottom:12px; cursor:pointer;
    }
    .bar-row .bl { font-size:12px; color:#374151; }
    .bar-row .bt { height:7px; background:#f3f4f6; overflow:hidden; }
    .bar-row .bf { height:100%; transition:width .7s cubic-bezier(.2,.8,.2,1); }
    .bar-row .bv { font-family:'JetBrains Mono',monospace; font-size:11px; color:#6b7280; text-align:right; }
    .bar-row:hover .bl { color:#d97706; }

    /* footer */
    .atl-footer { padding:20px 28px; border-top:1px solid #e5e7eb; font-size:11px; color:#9ca3af; line-height:1.7; background:#f0f2f5; }

    /* tooltip */
    .atl-tip {
      position:fixed; pointer-events:none; z-index:200;
      background:#ffffff; color:#111827;
      border:1px solid #e5e7eb;
      padding:14px 18px; min-width:160px;
      font-family:'JetBrains Mono',monospace;
      box-shadow:0 8px 30px rgba(0,0,0,.12);
      opacity:0; transition:opacity .08s;
    }
    .atl-tip.show { opacity:1; }
    .atl-tip .tn { font-size:10px; letter-spacing:.08em; text-transform:uppercase; color:#d97706; margin-bottom:4px; font-weight:700; }
    .atl-tip .tv { font-family:'Inter',sans-serif; font-size:28px; font-weight:800; line-height:1; color:#1e3a5f; }
    .atl-tip .ts { font-size:11px; color:#6b7280; margin-top:2px; }
    .atl-tip .tb { display:flex; flex-wrap:wrap; gap:6px; margin-top:8px; }
    .atl-tip .tb span { font-size:10px; color:#6b7280; display:flex; align-items:center; gap:4px; }
    .atl-tip .tb .td { width:7px; height:7px; border-radius:50%; }
  `;
  document.head.appendChild(styleEl);

  /* ── build DOM ── */
  root.innerHTML = `
<div class="atl-page">
  <!-- Page topbar -->
  <div class="atl-topbar">
    <div class="atl-topbar-left">
      <span class="atl-breadcrumb">ToxINsight</span>
      <span class="atl-sep">›</span>
      <span class="atl-page-title">Distribution Atlas</span>
    </div>
    <div class="atl-topbar-meta">237 species · 6 families · 124 territories</div>
  </div>

  <!-- Controls bar -->
  <div class="atl-controls-bar">
    <div class="atl-modebar" id="atl-modebar">
      <button data-mode="richness" class="active">Species Richness</button>
      <button data-mode="family">By Family</button>
      <button data-mode="species">Find Species</button>
    </div>
    <div class="atl-controls-right">
      <div class="atl-viewtog" id="atl-vtog">
        <button data-view="flat" class="active">Flat</button>
        <button data-view="globe">Globe</button>
      </div>
    </div>
  </div>

  <!-- Hero: map + sidebar -->
  <div class="atl-hero">
    <div class="atl-hero-inner">
      <!-- MAP -->
      <div class="atl-map-wrap" id="atl-map-wrap">
        <div class="atl-glow" id="atl-glow"></div>
        <canvas class="atl-stars" id="atl-stars"></canvas>
        <svg id="atl-svg" viewBox="0 0 1080 680" preserveAspectRatio="xMidYMid meet"></svg>

        <!-- legend -->
        <div class="atl-glass atl-mapleg" id="atl-leg"></div>

        <!-- drag hint -->
        <div class="atl-dragh" id="atl-dragh">⟳ Drag to rotate</div>

        <!-- family chips -->
        <div class="atl-chips-bar" id="atl-chips"></div>

        <!-- species search (hidden overlay, kept for JS compat) -->
        <div class="atl-searchbar" id="atl-sbar">
          <div class="atl-search-inner">
            <input type="text" id="atl-sinput" placeholder="Search scientific or common name…" autocomplete="off">
            <span class="sicon">⌕</span>
            <div class="atl-sres" id="atl-sres"></div>
          </div>
        </div>
      </div>

      <!-- SIDE PANEL -->
      <aside class="atl-side" id="atl-side">
        <div class="atl-side-head" id="atl-side-head">
          <div class="sh-label">Distribution Atlas</div>
          <h2>Venomous Snakes<br>of the World</h2>
          <div class="sh-meta">237 species · 6 families · 124 territories</div>
        </div>
        <div class="atl-side-body" id="atl-side-body"></div>
      </aside>
    </div>
  </div>

  <!-- STAT STRIP -->
  <div class="atl-stats">
    <div class="atl-stat"><div class="sv" id="s-sp">237</div><div class="sl">Species catalogued</div></div>
    <div class="atl-stat"><div class="sv" id="s-fam">6</div><div class="sl">Families</div></div>
    <div class="atl-stat"><div class="sv" id="s-cty">124</div><div class="sl">Countries &amp; territories</div></div>
    <div class="atl-stat"><div class="sv">35</div><div class="sl">Brazil (richest)</div></div>
  </div>

  <!-- ANALYTICS -->
  <div class="atl-analytics">
    <div class="atl-analytics-title">Distribution Analytics</div>
    <div class="atl-analytics-sub">Click any bar to jump to that view on the map.</div>
    <div class="atl-charts-grid">
      <div class="chart-card"><h3>Species by family</h3><div id="atl-fchart"></div></div>
      <div class="chart-card"><h3>Top 12 territories by species richness</h3><div id="atl-cchart"></div></div>
    </div>
  </div>

  <div class="atl-footer">
    Data compiled from The Reptile Database and the IUCN Red List. Country ranges are approximate.
    Built for ToxINsight — a venom protein research platform.
  </div>
</div>
<div class="atl-tip" id="atl-tip"></div>
`;

  /* ── D3 projections ── */
  const W = 1080, H = 680;
  const flatProj = d3.geoNaturalEarth1().scale(245).translate([W / 2, H / 2 + 10]);
  const globeProj = d3.geoOrthographic().scale(360).translate([W / 2, H / 2]).clipAngle(90).rotate([-15, -20, 0]);
  let view = 'flat', proj = flatProj, pFn = d3.geoPath(proj);

  const svg = d3.select('#atl-svg');
  const defs = svg.append('defs');

  /* globe atmosphere gradient */
  const atmoGrad = defs.append('radialGradient').attr('id','atmo-grad')
    .attr('cx','50%').attr('cy','45%').attr('r','52%');
  atmoGrad.append('stop').attr('offset','60%').attr('stop-color','#0b1e36').attr('stop-opacity',0);
  atmoGrad.append('stop').attr('offset','100%').attr('stop-color','#1b4578').attr('stop-opacity',.55);
  const atmoCircle = svg.append('circle').attr('cx', W/2).attr('cy', H/2)
    .attr('r', 292).attr('fill','url(#atmo-grad)').attr('opacity', 0);

  const gSphere = svg.append('path').attr('fill','#0a1526'); // Very dark navy for the ocean
  const gGrat   = svg.append('path').attr('fill','none').attr('stroke','rgba(255,255,255,.04)').attr('stroke-width',.5);
  const gCtry   = svg.append('g');

  /* star canvas */
  const starCanvas = document.getElementById('atl-stars') as HTMLCanvasElement;
  function drawStars() {
    const mapW = starCanvas.parentElement!.clientWidth;
    const mapH = starCanvas.parentElement!.clientHeight;
    starCanvas.width = mapW; starCanvas.height = mapH;
    const ctx = starCanvas.getContext('2d')!;
    ctx.clearRect(0,0,mapW,mapH);
    for (let i=0;i<180;i++){
      const x=Math.random()*mapW, y=Math.random()*mapH, r=Math.random()*.9+.2;
      ctx.beginPath(); ctx.arc(x,y,r,0,Math.PI*2);
      ctx.fillStyle=`rgba(255,255,255,${Math.random()*.5+.1})`; ctx.fill();
    }
  }
  drawStars();

  /* state */
  const state = { mode:'richness', family: null as string|null, speciesId:null as number|null, selected:null as any };

  const richMax = d3.max(Object.values(DATA.countries),(d:any)=>d.total) as number;
  const richScale = d3.scaleLinear()
    .domain([1, Math.max(2, richMax * 0.15), Math.max(5, richMax * 0.4), richMax])
    .range(['#1a3455', '#4a261e', '#7A2E18', '#B5502C'])
    .clamp(true);
  const NO = '#2e3c50'; // Slate gray for empty landmasses so they pop from the ocean

  function fillFor(iso:number){
    const cd = DATA.countries[String(Number(iso))];
    if(state.mode==='richness') return cd ? richScale(cd.total) : NO;
    if(state.mode==='family'){
      if(!cd) return NO;
      const entries = Object.entries(cd.family_counts as Record<string,number>).filter(([,v])=>(v as number)>0);
      if(!entries.length) return NO;

      // If a family chip filter is active
      if(state.family){
        const f = state.family as string;
        const fc = (cd.family_counts[f]||0) as number;
        if(!fc) return NO; // no species of that family → will be dimmed
        const famMx = d3.max(Object.values(DATA.countries),(d:any)=>d.family_counts[f]||0) as number||1;
        
        const c = d3.color(FC[f]);
        if(c) {
           c.opacity = 0.2 + 0.8 * (fc / famMx);
           return c.toString();
        }
        return FC[f];
      }
      
      // No specific family filter → show dominant family
      entries.sort((a,b)=>b[1]-a[1]);
      const domFam = entries[0][0];
      const domCount = entries[0][1];
      const allMax = d3.max(Object.values(DATA.countries),(d:any)=>{
        const e=Object.entries(d.family_counts as Record<string,number>).filter(([,v]:any)=>v>0);
        return e.length?(e.reduce((a:any,b:any)=>b[1]>a[1]?b:a) as any)[1]:0;
      }) as number||1;
      
      const c = d3.color(FC[domFam]);
      if(c) {
         c.opacity = 0.25 + 0.75 * (domCount / allMax);
         return c.toString();
      }
      return FC[domFam];
    }
    if(state.mode==='species'){
      if(state.speciesId===null||!cd) return NO;
      return cd.species_ids.includes(state.speciesId) ? FC[DATA.species[state.speciesId].family] : NO;
    }
    return NO;
  }

  function redraw(){
    pFn = d3.geoPath(proj);
    gSphere.attr('d', pFn({type:'Sphere'}));
    gGrat.attr('d', pFn(d3.geoGraticule10()));
    gCtry.selectAll('path.country-path').attr('d',pFn);
    if(view==='globe'){
      const r = (globeProj as any).scale();
      atmoCircle.attr('cx', W/2).attr('cy', H/2).attr('r', r+2).attr('opacity',.8);
    }
  }
  function recolor(){
    gCtry.selectAll('path.country-path')
      .transition().duration(220)
      .attr('fill',(d:any)=>fillFor(d.id))
      .attr('opacity',(d:any)=>{
        if(state.mode==='family' && state.family){
          const cd=DATA.countries[String(Number(d.id))];
          return (cd&&(cd.family_counts[state.family]||0)>0) ? 1 : 0.12;
        }
        return 1;
      });
    renderLeg();
  }

  /* rotate */
  let rotTimer:any=null;
  function stopRot(){ if(rotTimer){rotTimer.stop();rotTimer=null;} }
  function startRot(){ stopRot(); if(view!=='globe') return; rotTimer=d3.timer(()=>{const r=(globeProj as any).rotate();(globeProj as any).rotate([r[0]+.1,r[1],r[2]]);redraw();}); }

  /* drag to rotate */
  svg.call(d3.drag()
    .on('start',()=>{ if(view!=='globe') return; stopRot(); })
    .on('drag',(e:any)=>{ if(view!=='globe') return; const r=(globeProj as any).rotate();(globeProj as any).rotate([r[0]+e.dx*.25,r[1]-e.dy*.25,r[2]]);redraw(); })
    .on('end',()=>{ if(view!=='globe') return; setTimeout(startRot,2200); }));

  /* view toggle */
  document.getElementById('atl-vtog')!.addEventListener('click',(e)=>{
    const btn=(e.target as HTMLElement).closest('button[data-view]') as HTMLButtonElement|null; if(!btn) return;
    const v=btn.dataset.view!; if(v===view) return;
    view=v; proj=v==='globe'?globeProj:flatProj; stopRot(); redraw();
    document.querySelectorAll('#atl-vtog button').forEach(b=>b.classList.toggle('active',(b as HTMLButtonElement).dataset.view===v));
    d3.select('#atl-svg').classed('grab',v==='globe');
    const stars=document.getElementById('atl-stars')!;
    stars.classList.toggle('show',v==='globe');
    atmoCircle.transition().duration(600).attr('opacity',v==='globe'?.8:0);
    document.getElementById('atl-glow')!.style.background=v==='globe'
      ? 'radial-gradient(ellipse 60% 60% at 50% 50%, rgba(30,80,160,0.35) 0%, transparent 70%)'
      : 'radial-gradient(ellipse 55% 50% at 48% 52%, rgba(30,58,95,0.45) 0%, transparent 70%)';
    if(v==='globe'){
      const h=document.getElementById('atl-dragh')!; h.classList.add('show'); startRot(); setTimeout(()=>h.classList.remove('show'),3500);
    }
  });

  /* mode toggle */
  document.getElementById('atl-modebar')!.addEventListener('click',(e)=>{
    const btn=(e.target as HTMLElement).closest('button[data-mode]') as HTMLButtonElement|null; if(!btn) return;
    state.mode=btn.dataset.mode!;
    document.querySelectorAll('#atl-modebar button').forEach(b=>b.classList.remove('active')); btn.classList.add('active');
    (document.getElementById('atl-chips') as HTMLElement).classList.toggle('show', state.mode==='family');
    (document.getElementById('atl-sbar') as HTMLElement).classList.toggle('show', false);
    if(state.mode==='species') showSideSpeciesSearch();
    else if(state.mode==='richness'){ state.family=null; showSideDefault(); }
    else if(state.mode==='family'){ state.family=null; buildChips(); showSideFamilies(); }
    recolor();
  });

  /* legend */
  function renderLeg(){
    const el=document.getElementById('atl-leg')!;
    if(state.mode==='richness'){
      el.innerHTML=`<div class="lt">Species richness</div><div class="leg-grad"></div><div class="leg-lbls"><span>0</span><span>${richMax}</span></div>`;
    } else if(state.mode==='family'){
      // Show all families as a color key
      el.innerHTML=`<div class="lt">${state.family?state.family+' (filtered)':'All Families'}</div>`+
        DATA.families.map((f:any)=>`<div class="leg-frow" style="margin-bottom:5px;opacity:${!state.family||f.name===state.family?1:0.4}"><span class="d" style="background:${f.color}"></span>${f.name}<span style="font-size:10px;color:rgba(200,220,240,.6);margin-left:5px">${f.count}</span></div>`).join('');
    } else {
      if(state.speciesId===null){el.innerHTML=`<div class="lt">Find species</div><div style="color:rgba(160,180,210,.4);font-size:11px">Select from sidebar →</div>`;return;}
      const sp=DATA.species[state.speciesId];
      el.innerHTML=`<div class="lt">Selected</div><div class="leg-spname">${sp.scientific_name}</div><div style="font-size:11px;color:rgba(160,180,210,.5)">${sp.common_name}</div><div class="leg-frow" style="margin-top:8px"><span class="d" style="background:${FC[sp.family]}"></span>${sp.family}</div>`;
    }
  }

  /* chips — act as optional family highlight filters */
  function buildChips(){
    const el=document.getElementById('atl-chips')!;
    el.innerHTML=`<div class="atl-chip ${!state.family?'active':''}" data-fam=""><span class="cdot" style="background:rgba(255,255,255,.4)"></span>All families</div>`+
      DATA.families.map((f:any)=>`<div class="atl-chip ${f.name===state.family?'active':''}" data-fam="${f.name}"><span class="cdot" style="background:${f.color}"></span>${f.name}<span class="cn">${f.count}</span></div>`).join('');
    el.querySelectorAll('.atl-chip').forEach(c=>c.addEventListener('click',()=>{
      const fam=(c as HTMLElement).dataset.fam!;
      // Toggle off if already active
      state.family = (fam===state.family||fam==='') ? null : fam;
      el.querySelectorAll('.atl-chip').forEach(x=>x.classList.remove('active'));
      el.querySelector(`[data-fam="${state.family??''}"]`)?.classList.add('active');
      recolor();
    }));
  }

  /* species search */
  const sinput=document.getElementById('atl-sinput') as HTMLInputElement;
  const sres=document.getElementById('atl-sres')!;
  sinput.addEventListener('input',()=>{
    const q=sinput.value.trim().toLowerCase(); if(q.length<2){sres.classList.remove('show');sidesinput&&sideSres(sidesinput.value);return;}
    const hits=DATA.species.filter((s:any)=>s.scientific_name.toLowerCase().includes(q)||s.common_name.toLowerCase().includes(q)).slice(0,14);
    const renderHits = hits.length ? hits.map((s:any)=>`
      <div class="ri" data-id="${s.id}" style="padding: 10px 14px; cursor: pointer; border-bottom: 1px solid #f3f4f6; display: flex; flex-direction: column; gap: 4px; transition: background 0.15s;" onmouseover="this.style.background='#f9fafb'" onmouseout="this.style.background='transparent'">
        <div style="display: flex; justify-content: space-between; align-items: center;">
          <span class="rs" style="font-weight: 600; color: #111827; font-size: 14px; font-style: italic;">${s.scientific_name}</span>
          <span class="rf" style="font-size: 10px; font-weight: 700; color: #6b7280; text-transform: uppercase; letter-spacing: 0.5px; background: #f3f4f6; padding: 2px 6px; border-radius: 4px;">${s.family}</span>
        </div>
        <span class="rc" style="font-size: 13px; color: #6b7280;">${s.common_name}</span>
      </div>
    `).join('') : `<div class="ri" style="padding: 14px; color: #6b7280; font-size: 13px; text-align: center;">No matches found</div>`;
    sres.innerHTML = renderHits;
    sres.querySelectorAll('.ri[data-id]').forEach(r=>r.addEventListener('click',()=>selectSp(+((r as HTMLElement).dataset.id!))));
    sres.classList.add('show');
  });
  document.addEventListener('click',(e)=>{ if(!(e.target as HTMLElement).closest('#atl-sbar')) sres.classList.remove('show'); });

  let sidesinput:HTMLInputElement|null=null;
  function sideSres(q:string){
    const el=document.getElementById('atl-side-sres'); if(!el) return;
    const ql=q.trim().toLowerCase();
    if(ql.length<2){el.innerHTML='';return;}
    const hits=DATA.species.filter((s:any)=>s.scientific_name.toLowerCase().includes(ql)||s.common_name.toLowerCase().includes(ql)).slice(0,12);
    const renderHits = hits.length ? hits.map((s:any)=>`
      <div class="ri" data-id="${s.id}" style="padding: 10px 14px; cursor: pointer; border-bottom: 1px solid #f3f4f6; display: flex; flex-direction: column; gap: 4px; transition: background 0.15s;" onmouseover="this.style.background='#f9fafb'" onmouseout="this.style.background='transparent'">
        <div style="display: flex; justify-content: space-between; align-items: center;">
          <span class="rs" style="font-weight: 600; color: #111827; font-size: 14px; font-style: italic;">${s.scientific_name}</span>
          <span class="rf" style="font-size: 10px; font-weight: 700; color: #6b7280; text-transform: uppercase; letter-spacing: 0.5px; background: #f3f4f6; padding: 2px 6px; border-radius: 4px;">${s.family}</span>
        </div>
        <span class="rc" style="font-size: 13px; color: #6b7280;">${s.common_name}</span>
      </div>
    `).join('') : `<div class="ri" style="padding: 14px; color: #6b7280; font-size: 13px; text-align: center;">No matches found</div>`;
    el.innerHTML = renderHits;
    el.querySelectorAll('.ri[data-id]').forEach(r=>r.addEventListener('click',()=>selectSp(+((r as HTMLElement).dataset.id!))));
  }

  function showSideFamilies(){
    document.getElementById('atl-side-head')!.innerHTML=`<div class="sh-label">By Family</div><h2>All Families</h2><div class="sh-meta">Click a family to filter the map</div>`;
    document.getElementById('atl-side-body')!.innerHTML=
      DATA.families.map((f:any)=>`
        <div class="sp-entry fam-row" data-fam="${f.name}" style="border-left-color:${f.color};cursor:pointer;padding:10px 12px;margin-bottom:8px;transition:all .2s ease;border-radius:0 6px 6px 0;position:relative;overflow:hidden;" onmouseover="this.style.background='#f9fafb';this.style.transform='translateX(4px)';" onmouseout="this.style.background='transparent';this.style.transform='translateX(0)';">
          <div style="display:flex;align-items:center;gap:8px;margin-bottom:3px">
            <span style="width:10px;height:10px;border-radius:50%;background:${f.color};flex:none"></span>
            <span class="se-sci" style="font-style:normal;font-size:14px;font-weight:700;color:#111827">${f.name}</span>
            <span style="margin-left:auto;font-family:'JetBrains Mono',monospace;font-size:13px;font-weight:700;color:${f.color}">${f.count}</span>
          </div>
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <div class="se-com">species worldwide</div>
            <div style="font-size:10px;font-weight:600;color:#9ca3af;text-transform:uppercase;letter-spacing:0.5px;">Click to filter →</div>
          </div>
        </div>`).join('');
    document.querySelectorAll('#atl-side-body .fam-row').forEach(row=>{
      row.addEventListener('click',()=>{
        const fam=(row as HTMLElement).dataset.fam!;
        state.family = fam===state.family ? null : fam;
        buildChips();
        recolor();
        // highlight active row
        document.querySelectorAll('#atl-side-body .fam-row').forEach(r=>{
          (r as HTMLElement).style.background = (r as HTMLElement).dataset.fam===state.family ? '#fef3c7' : '';
        });
      });
    });
  }

  function showSideSpeciesSearch(){
    document.getElementById('atl-side-head')!.innerHTML=`<div class="sh-label">Find Species</div><h2>Search by Name</h2><div class="sh-meta">Type a scientific or common name</div>`;
    document.getElementById('atl-side-body')!.innerHTML=`
      <div style="margin-bottom:14px">
        <input id="atl-side-sinput" type="text" placeholder="e.g. Naja naja, King Cobra…" autocomplete="off"
          style="width:100%;box-sizing:border-box;padding:11px 14px;border:1.5px solid #d1d5db;background:#f9fafb;color:#111827;font-size:14px;font-family:'Inter',sans-serif;outline:none;border-radius:0;"
          onfocus="this.style.borderColor='#d97706'" onblur="this.style.borderColor='#d1d5db'">
      </div>
      <div id="atl-side-sres" style="border:1px solid #e5e7eb;"></div>
      <div style="margin-top:18px;font-size:12px;color:#9ca3af;line-height:1.7">
        Start typing to find a species. Select one to highlight its range on the map.
      </div>`;
    sidesinput=document.getElementById('atl-side-sinput') as HTMLInputElement;
    sidesinput.addEventListener('input',()=>sideSres(sidesinput!.value));
    sidesinput.focus();
  }

  function selectSp(id:number){
    state.speciesId=id; sinput.value=DATA.species[id].scientific_name; sres.classList.remove('show'); recolor();
    const sp=DATA.species[id];
    showSideSpecies(sp);
    sidesinput=null;
  }

  /* tooltip */
  const tip=document.getElementById('atl-tip')!;
  function showTip(e:MouseEvent,iso:number){
    const cd=DATA.countries[String(Number(iso))];
    let html='';
    if(!cd){ html=`<div class="tn">${isoName(iso)}</div><div class="ts">No recorded species</div>`; }
    else if(state.mode==='species'){
      if(state.speciesId===null) { tip.classList.remove('show'); return; }
      const has=state.speciesId!==null&&cd.species_ids.includes(state.speciesId);
      html=`<div class="tn">${cd.name}</div><div class="tv">${has?'✓':'-'}</div><div class="ts">${has?'Species present':'Not recorded here'}</div>`;
    } else if(state.mode==='family') {
      if(state.family===null) { tip.classList.remove('show'); return; }
      const fcount = (cd.family_counts as Record<string,number>)[state.family!] || 0;
      html=`<div class="tn">${cd.name}</div><div class="tv">${fcount}</div><div class="ts">${state.family} species</div>`;
    } else {
      const bd=Object.entries(cd.family_counts as Record<string,number>).sort((a,b)=>b[1]-a[1]).map(([f,n])=>`<span><span class="td" style="background:${FC[f]}"></span>${f} ${n}</span>`).join('');
      html=`<div class="tn">${cd.name}</div><div class="tv">${cd.total}</div><div class="ts">venomous species</div><div class="tb">${bd}</div>`;
    }
    tip.innerHTML=html;
    tip.style.left=(e.clientX+20)+'px'; tip.style.top=(e.clientY-10)+'px';
    tip.classList.add('show');
  }
  function moveTip(e:MouseEvent){ tip.style.left=(e.clientX+20)+'px'; tip.style.top=(e.clientY-10)+'px'; }
  function hideTip(){ tip.classList.remove('show'); }
  function isoName(iso:number){ return DATA.countries[String(Number(iso))]?.name??'Unlisted territory'; }

  /* side panel */
  function showSideDefault(){
    const top=Object.values(DATA.countries as Record<string,any>).sort((a:any,b:any)=>b.total-a.total).slice(0,12);
    document.getElementById('atl-side-head')!.innerHTML=`<div class="sh-label">Distribution Atlas</div><h2>Select a Territory</h2><div class="sh-meta">Click any country on the map to explore</div>`;
    document.getElementById('atl-side-body')!.innerHTML=`<div class="hint-big"><strong>237 Species Worldwide</strong>Hover any territory to see its count. Click to explore its full species roster.</div><div class="fam-sec" style="margin-top:20px">Richest territories</div><ul class="top-list">${top.map((c:any)=>`<li data-iso="${c.iso}"><span>${c.name}</span><span>${c.total}</span></li>`).join('')}</ul>`;
    document.querySelectorAll('#atl-side-body .top-list li').forEach(li=>li.addEventListener('click',()=>showSideCountry(+((li as HTMLElement).dataset.iso!))));
  }

  function showSideCountry(iso:number){
    const cd=DATA.countries[String(Number(iso))];
    if(!cd){ document.getElementById('atl-side-head')!.innerHTML=`<div class="sh-label">Territory</div><h2>${isoName(iso)}</h2><div class="sh-meta">No recorded venomous species</div>`; document.getElementById('atl-side-body')!.innerHTML=`<button class="side-close" id="sc">Close</button>`; (document.getElementById('sc') as HTMLElement).onclick=()=>{showSideDefault();gCtry.selectAll('path.country-path').classed('dim',false);}; return; }
    const byFam:Record<string,any[]>={};
    cd.species_ids.forEach((id:number)=>{const s=DATA.species[id];(byFam[s.family]=byFam[s.family]||[]).push(s);});
    const order=DATA.families.map((f:any)=>f.name).filter((f:string)=>byFam[f]);
    let body='';
    order.forEach((fam:string)=>{
      body+=`<div class="fam-sec"><span class="fd" style="background:${FC[fam]}"></span>${fam} · ${byFam[fam].length}</div>`;
      byFam[fam].sort((a:any,b:any)=>a.scientific_name.localeCompare(b.scientific_name)).forEach((s:any)=>{
        body+=`<div class="sp-entry" style="border-left-color:${FC[fam]}"><div class="se-sci">${s.scientific_name}</div><div class="se-com">${s.common_name}</div></div>`;
      });
    });
    document.getElementById('atl-side-head')!.innerHTML=`<button class="side-close" id="sc">✕ Close</button><div class="sh-label">Territory</div><h2>${cd.name}</h2><div class="sh-meta">${cd.total} venomous species</div>`;
    document.getElementById('atl-side-body')!.innerHTML=body;
    (document.getElementById('sc') as HTMLElement).onclick=()=>{showSideDefault();gCtry.selectAll('path.country-path').classed('dim',false);};
  }

  function showSideSpecies(sp:any){
    document.getElementById('atl-side-head')!.innerHTML=`<div class="sh-label">${sp.family}</div><h2 style="font-style:italic">${sp.scientific_name}</h2><div class="sh-meta">${sp.common_name} · ${sp.countries.length} territories</div>`;
    document.getElementById('atl-side-body')!.innerHTML=`<div class="fam-sec">Found in</div>${sp.countries.map((c:string)=>`<div class="sp-terr">↗ ${c}</div>`).join('')}${sp.range_note?`<div class="range-note">Note: ${sp.range_note}</div>`:''}`;
  }

  /* bar charts */
  function buildFamChart(){
    const el=document.getElementById('atl-fchart')!;
    const mx=d3.max(DATA.families,(f:any)=>f.count) as number;
    el.innerHTML=DATA.families.map((f:any)=>`<div class="bar-row" data-fam="${f.name}"><div class="bl">${f.name}</div><div class="bt"><div class="bf" style="width:0%;background:${f.color}"></div></div><div class="bv">${f.count}</div></div>`).join('');
    requestAnimationFrame(()=>{ el.querySelectorAll('.bar-row').forEach(r=>{const f=DATA.families.find((x:any)=>x.name===(r as HTMLElement).dataset.fam);(r.querySelector('.bf') as HTMLElement).style.width=(f.count/mx*100)+'%';}); });
    el.querySelectorAll('.bar-row').forEach(r=>r.addEventListener('click',()=>{
      state.mode='family'; state.family=(r as HTMLElement).dataset.fam!;
      document.querySelectorAll('#atl-modebar button').forEach(b=>b.classList.remove('active'));
      (document.querySelector('#atl-modebar button[data-mode="family"]') as HTMLElement).classList.add('active');
      document.getElementById('atl-chips')!.classList.add('show'); document.getElementById('atl-sbar')!.classList.remove('show');
      buildChips(); recolor();
      root.scrollIntoView({behavior:'smooth'});
    }));
  }

  function buildCtyChart(){
    const el=document.getElementById('atl-cchart')!;
    const top=Object.values(DATA.countries as Record<string,any>).sort((a:any,b:any)=>b.total-a.total).slice(0,12);
    const mx=(top[0] as any).total;
    el.innerHTML=top.map((c:any)=>`<div class="bar-row" data-iso="${c.iso}"><div class="bl">${c.name}</div><div class="bt"><div class="bf" style="width:0%;background:#d97706"></div></div><div class="bv">${c.total}</div></div>`).join('');
    requestAnimationFrame(()=>{ el.querySelectorAll('.bar-row').forEach(r=>{const c=DATA.countries[String(Number((r as HTMLElement).dataset.iso!))];(r.querySelector('.bf') as HTMLElement).style.width=(c.total/mx*100)+'%';}); });
    el.querySelectorAll('.bar-row').forEach(r=>r.addEventListener('click',()=>{ showSideCountry(+((r as HTMLElement).dataset.iso!)); root.scrollIntoView({behavior:'smooth'}); }));
  }

  /* load topoJSON */
  fetch('https://cdn.jsdelivr.net/npm/world-atlas@2/countries-50m.json').then(r=>r.json()).then(topo=>{
    const geo=topojson.feature(topo,topo.objects.countries);
    gCtry.selectAll('path.country-path').data(geo.features).join('path')
      .attr('class','country-path')
      .attr('d',pFn)
      .attr('fill',(d:any)=>fillFor(d.id))
      .attr('stroke','rgba(255,255,255,.12)').attr('stroke-width',.4)
      .on('mousemove',(e:MouseEvent,d:any)=>{showTip(e,d.id);moveTip(e);})
      .on('mouseenter',(e:MouseEvent,d:any)=>showTip(e,d.id))
      .on('mouseleave',()=>hideTip())
      .on('click',(_:any,d:any)=>showSideCountry(d.id));
    renderLeg();
  });

  buildChips(); buildFamChart(); buildCtyChart(); showSideDefault();
}
