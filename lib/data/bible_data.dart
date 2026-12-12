import '../models/bible_passage.dart';

/// Base biblique hors ligne (Louis Segond 1910) :
/// - Les 66 livres canoniques (39 AT + 27 NT) avec leur thème principal
/// - Des passages clés (verset, contexte environnant et commentaire) couvrant
///   toutes les cases du plateau et les principaux versets du jeu.
class BibleData {
  static const List<BibleBookInfo> allBooks = [
    // --- ANCIEN TESTAMENT (39 livres) ---
    BibleBookInfo(
      nom: 'Genèse',
      testament: 'Ancien Testament',
      chapitres: 50,
      themePrincipal: 'Création, chute, déluge et alliances avec les patriarches (Abraham, Isaac, Jacob, Joseph).',
    ),
    BibleBookInfo(
      nom: 'Exode',
      testament: 'Ancien Testament',
      chapitres: 40,
      themePrincipal: 'Délivrance d\'Israël hors d\'Égypte, Pâque, Loi au Sinaï et construction du Tabernacle.',
    ),
    BibleBookInfo(
      nom: 'Lévitique',
      testament: 'Ancien Testament',
      chapitres: 27,
      themePrincipal: 'Sainteté de Dieu, sacrifices, sacerdoce et vie communautaire d\'un peuple mis à part.',
    ),
    BibleBookInfo(
      nom: 'Nombres',
      testament: 'Ancien Testament',
      chapitres: 36,
      themePrincipal: 'Marche d\'Israël au désert, recensements, fidélité de Dieu malgré les murmures.',
    ),
    BibleBookInfo(
      nom: 'Deutéronome',
      testament: 'Ancien Testament',
      chapitres: 34,
      themePrincipal: 'Rappel de la Loi par Moïse avant l\'entrée en Canaan et appel à aimer Dieu de tout son cœur.',
    ),
    BibleBookInfo(
      nom: 'Josué',
      testament: 'Ancien Testament',
      chapitres: 24,
      themePrincipal: 'Conquête et partage de la Terre promise sous la conduite de Josué.',
    ),
    BibleBookInfo(
      nom: 'Juges',
      testament: 'Ancien Testament',
      chapitres: 21,
      themePrincipal: 'Cycles d\'infidélité d\'Israël, oppression et délivrances par des juges suscités par Dieu.',
    ),
    BibleBookInfo(
      nom: 'Ruth',
      testament: 'Ancien Testament',
      chapitres: 4,
      themePrincipal: 'Fidélité de Ruth envers Naomi et rédemption par Boaz dans la lignée de David.',
    ),
    BibleBookInfo(
      nom: '1 Samuel',
      testament: 'Ancien Testament',
      chapitres: 31,
      themePrincipal: 'Transition vers la royauté en Israël : Samuel, Saül et l\'onction de David.',
    ),
    BibleBookInfo(
      nom: '2 Samuel',
      testament: 'Ancien Testament',
      chapitres: 24,
      themePrincipal: 'Règne de David, alliance davidique (2 Samuel 7) et leçons de repentance.',
    ),
    BibleBookInfo(
      nom: '1 Rois',
      testament: 'Ancien Testament',
      chapitres: 22,
      themePrincipal: 'Sagesse de Salomon, construction du Temple, division du royaume et ministère d\'Élie.',
    ),
    BibleBookInfo(
      nom: '2 Rois',
      testament: 'Ancien Testament',
      chapitres: 25,
      themePrincipal: 'Ministère d\'Élisée, déclin des royaumes d\'Israël et de Juda jusqu\'à l\'exil.',
    ),
    BibleBookInfo(
      nom: '1 Chroniques',
      testament: 'Ancien Testament',
      chapitres: 29,
      themePrincipal: 'Généalogies d\'Israël et règne de David centré sur le culte et l\'arche de l\'alliance.',
    ),
    BibleBookInfo(
      nom: '2 Chroniques',
      testament: 'Ancien Testament',
      chapitres: 36,
      themePrincipal: 'Règne de Salomon, réformes des rois fidèles de Juda et appel à la repentance.',
    ),
    BibleBookInfo(
      nom: 'Esdras',
      testament: 'Ancien Testament',
      chapitres: 10,
      themePrincipal: 'Retour d\'exil à Jérusalem, reconstruction du Temple et réforme spirituelle.',
    ),
    BibleBookInfo(
      nom: 'Néhémie',
      testament: 'Ancien Testament',
      chapitres: 13,
      themePrincipal: 'Reconstruction des murailles de Jérusalem dans la prière et le courage.',
    ),
    BibleBookInfo(
      nom: 'Esther',
      testament: 'Ancien Testament',
      chapitres: 10,
      themePrincipal: 'Providence silencieuse de Dieu qui préserve son peuple grâce au courage d\'Esther.',
    ),
    BibleBookInfo(
      nom: 'Job',
      testament: 'Ancien Testament',
      chapitres: 42,
      themePrincipal: 'Souffrance du juste, souveraineté de Dieu et persévérance dans l\'épreuve.',
    ),
    BibleBookInfo(
      nom: 'Psaumes',
      testament: 'Ancien Testament',
      chapitres: 150,
      themePrincipal: 'Recueil de prières, louanges, lamentations et chants messianiques d\'Israël.',
    ),
    BibleBookInfo(
      nom: 'Proverbes',
      testament: 'Ancien Testament',
      chapitres: 31,
      themePrincipal: 'Sagesse pratique au quotidien fondée sur la crainte de l\'Éternel.',
    ),
    BibleBookInfo(
      nom: 'Ecclésiaste',
      testament: 'Ancien Testament',
      chapitres: 12,
      themePrincipal: 'Quête du sens de la vie et conclusion : craindre Dieu et observer ses commandements.',
    ),
    BibleBookInfo(
      nom: 'Cantique des Cantiques',
      testament: 'Ancien Testament',
      chapitres: 8,
      themePrincipal: 'Célébration poétique de l\'amour fidèle et image de l\'amour entre Dieu et son peuple.',
    ),
    BibleBookInfo(
      nom: 'Ésaïe',
      testament: 'Ancien Testament',
      chapitres: 66,
      themePrincipal: 'Sainteté de Dieu, jugement, consolation et prophéties du Serviteur souffrant (Messie).',
    ),
    BibleBookInfo(
      nom: 'Jérémie',
      testament: 'Ancien Testament',
      chapitres: 52,
      themePrincipal: 'Appels à la repentance avant l\'exil et promesse d\'une Nouvelle Alliance.',
    ),
    BibleBookInfo(
      nom: 'Lamentations',
      testament: 'Ancien Testament',
      chapitres: 5,
      themePrincipal: 'Deuil sur la chute de Jérusalem et espérance dans les bontés renouvelées de Dieu.',
    ),
    BibleBookInfo(
      nom: 'Ézéchiel',
      testament: 'Ancien Testament',
      chapitres: 48,
      themePrincipal: 'Gloire de Dieu parmi les exilés, responsabilité personnelle et promesse d\'un cœur nouveau.',
    ),
    BibleBookInfo(
      nom: 'Daniel',
      testament: 'Ancien Testament',
      chapitres: 12,
      themePrincipal: 'Fidélité à Dieu à Babylone et visions de la souveraineté divine sur les empires.',
    ),
    BibleBookInfo(
      nom: 'Osée',
      testament: 'Ancien Testament',
      chapitres: 14,
      themePrincipal: 'Amour fidèle de Dieu envers un peuple infidèle et appel à revenir à Lui.',
    ),
    BibleBookInfo(
      nom: 'Joël',
      testament: 'Ancien Testament',
      chapitres: 3,
      themePrincipal: 'Jour de l\'Éternel, repentance du cœur et promesse de l\'effusion de l\'Esprit.',
    ),
    BibleBookInfo(
      nom: 'Amos',
      testament: 'Ancien Testament',
      chapitres: 9,
      themePrincipal: 'Justice sociale, droiture et rejet du culte hypocrite.',
    ),
    BibleBookInfo(
      nom: 'Abdias',
      testament: 'Ancien Testament',
      chapitres: 1,
      themePrincipal: 'Jugement de l\'orgueil d\'Édom et restauration finale d\'Israël.',
    ),
    BibleBookInfo(
      nom: 'Jonas',
      testament: 'Ancien Testament',
      chapitres: 4,
      themePrincipal: 'Miséricorde universelle de Dieu qui s\'étend jusqu\'à Ninive.',
    ),
    BibleBookInfo(
      nom: 'Michée',
      testament: 'Ancien Testament',
      chapitres: 7,
      themePrincipal: 'Justice, miséricorde, marche humble avec Dieu et naissance du Messie à Bethléem.',
    ),
    BibleBookInfo(
      nom: 'Nahum',
      testament: 'Ancien Testament',
      chapitres: 3,
      themePrincipal: 'Justice de Dieu face à la cruauté de Ninive et refuge pour ceux qui se confient en Lui.',
    ),
    BibleBookInfo(
      nom: 'Habakuk',
      testament: 'Ancien Testament',
      chapitres: 3,
      themePrincipal: 'Dialogue avec Dieu sur le mal : « Le juste vivra par sa foi ».',
    ),
    BibleBookInfo(
      nom: 'Sophonie',
      testament: 'Ancien Testament',
      chapitres: 3,
      themePrincipal: 'Purification au Jour de l\'Éternel et joie de Dieu au milieu d\'un reste humble.',
    ),
    BibleBookInfo(
      nom: 'Aggée',
      testament: 'Ancien Testament',
      chapitres: 2,
      themePrincipal: 'Encouragement à rebâtir la maison de Dieu en priorité.',
    ),
    BibleBookInfo(
      nom: 'Zacharie',
      testament: 'Ancien Testament',
      chapitres: 14,
      themePrincipal: 'Visions de restauration et promesses messianiques du Roi humble.',
    ),
    BibleBookInfo(
      nom: 'Malachie',
      testament: 'Ancien Testament',
      chapitres: 4,
      themePrincipal: 'Fidélité dans les offrandes et annonce du messager qui prépare le chemin du Seigneur.',
    ),

    // --- NOUVEAU TESTAMENT (27 livres) ---
    BibleBookInfo(
      nom: 'Matthieu',
      testament: 'Nouveau Testament',
      chapitres: 28,
      themePrincipal: 'Jésus, le Messie-Roi promis, accomplissant les Écritures et donnant la Grande Commission.',
    ),
    BibleBookInfo(
      nom: 'Marc',
      testament: 'Nouveau Testament',
      chapitres: 16,
      themePrincipal: 'Jésus, le Serviteur puissant en actes, venu donner sa vie en rançon pour plusieurs.',
    ),
    BibleBookInfo(
      nom: 'Luc',
      testament: 'Nouveau Testament',
      chapitres: 24,
      themePrincipal: 'Jésus, Sauveur compatissant venu chercher et sauver ce qui était perdu.',
    ),
    BibleBookInfo(
      nom: 'Jean',
      testament: 'Nouveau Testament',
      chapitres: 21,
      themePrincipal: 'Jésus, le Fils de Dieu et la Parole faite chair, donnant la vie éternelle à qui croit.',
    ),
    BibleBookInfo(
      nom: 'Actes',
      testament: 'Nouveau Testament',
      chapitres: 28,
      themePrincipal: 'Naissance de l\'Église à la Pentecôte et expansion de l\'Évangile par le Saint-Esprit.',
    ),
    BibleBookInfo(
      nom: 'Romains',
      testament: 'Nouveau Testament',
      chapitres: 16,
      themePrincipal: 'L\'Évangile de la justification par la foi, la vie dans l\'Esprit et l\'unité de l\'Église.',
    ),
    BibleBookInfo(
      nom: '1 Corinthiens',
      testament: 'Nouveau Testament',
      chapitres: 16,
      themePrincipal: 'Unité de l\'Église, sainteté, dons spirituels, primauté de l\'amour (ch. 13) et résurrection.',
    ),
    BibleBookInfo(
      nom: '2 Corinthiens',
      testament: 'Nouveau Testament',
      chapitres: 13,
      themePrincipal: 'Ministère de la réconciliation, consolation et puissance de Dieu dans la faiblesse.',
    ),
    BibleBookInfo(
      nom: 'Galates',
      testament: 'Nouveau Testament',
      chapitres: 6,
      themePrincipal: 'Liberté chrétienne par la grâce et marche selon le fruit de l\'Esprit.',
    ),
    BibleBookInfo(
      nom: 'Éphésiens',
      testament: 'Nouveau Testament',
      chapitres: 6,
      themePrincipal: 'Bénédictions spirituelles en Christ, unité du Corps et armure spirituelle.',
    ),
    BibleBookInfo(
      nom: 'Philippiens',
      testament: 'Nouveau Testament',
      chapitres: 4,
      themePrincipal: 'Joie en Christ dans toutes les circonstances, humilité et paix de Dieu.',
    ),
    BibleBookInfo(
      nom: 'Colossiens',
      testament: 'Nouveau Testament',
      chapitres: 4,
      themePrincipal: 'Suprématie et plénitude de Christ au-dessus de toute chose.',
    ),
    BibleBookInfo(
      nom: '1 Thessaloniciens',
      testament: 'Nouveau Testament',
      chapitres: 5,
      themePrincipal: 'Encouragement dans la persécution, sainteté et espérance du retour du Seigneur.',
    ),
    BibleBookInfo(
      nom: '2 Thessaloniciens',
      testament: 'Nouveau Testament',
      chapitres: 3,
      themePrincipal: 'Persévérance, discernement face aux faux enseignements et fidélité au travail.',
    ),
    BibleBookInfo(
      nom: '1 Timothée',
      testament: 'Nouveau Testament',
      chapitres: 6,
      themePrincipal: 'Saine doctrine, piété et organisation de l\'Église locale.',
    ),
    BibleBookInfo(
      nom: '2 Timothée',
      testament: 'Nouveau Testament',
      chapitres: 4,
      themePrincipal: 'Fidélité à l\'Évangile, inspiration des Écritures et transmission à des témoins fidèles.',
    ),
    BibleBookInfo(
      nom: 'Tite',
      testament: 'Nouveau Testament',
      chapitres: 3,
      themePrincipal: 'Lien entre la grâce de Dieu, la saine doctrine et les bonnes œuvres.',
    ),
    BibleBookInfo(
      nom: 'Philémon',
      testament: 'Nouveau Testament',
      chapitres: 1,
      themePrincipal: 'Réconciliation fraternelle et pardon en Christ entre Philémon et Onésime.',
    ),
    BibleBookInfo(
      nom: 'Hébreux',
      testament: 'Nouveau Testament',
      chapitres: 13,
      themePrincipal: 'Supériorité de Christ, souverain sacrificateur, foi (ch. 11) et persévérance.',
    ),
    BibleBookInfo(
      nom: 'Jacques',
      testament: 'Nouveau Testament',
      chapitres: 5,
      themePrincipal: 'Foi vivante démontrée par les œuvres, maîtrise de la langue et sagesse d\'en haut.',
    ),
    BibleBookInfo(
      nom: '1 Pierre',
      testament: 'Nouveau Testament',
      chapitres: 5,
      themePrincipal: 'Espérance vivante et témoignage saint au milieu des épreuves.',
    ),
    BibleBookInfo(
      nom: '2 Pierre',
      testament: 'Nouveau Testament',
      chapitres: 3,
      themePrincipal: 'Croissance spirituelle, vigilance contre les faux docteurs et promesse des nouveaux cieux.',
    ),
    BibleBookInfo(
      nom: '1 Jean',
      testament: 'Nouveau Testament',
      chapitres: 5,
      themePrincipal: 'Communion avec Dieu dans la lumière, amour fraternel et assurance du salut.',
    ),
    BibleBookInfo(
      nom: '2 Jean',
      testament: 'Nouveau Testament',
      chapitres: 1,
      themePrincipal: 'Marcher dans la vérité et l\'amour avec discernement.',
    ),
    BibleBookInfo(
      nom: '3 Jean',
      testament: 'Nouveau Testament',
      chapitres: 1,
      themePrincipal: 'Hospitalité envers les ouvriers de la vérité et soutien mutuel.',
    ),
    BibleBookInfo(
      nom: 'Jude',
      testament: 'Nouveau Testament',
      chapitres: 1,
      themePrincipal: 'Combattre pour la foi transmise aux saints et s\'édifier dans l\'amour de Dieu.',
    ),
    BibleBookInfo(
      nom: 'Apocalypse',
      testament: 'Nouveau Testament',
      chapitres: 22,
      themePrincipal: 'Victoire finale de l\'Agneau, persévérance des saints et Nouvelle Jérusalem.',
    ),
  ];

  static const List<BiblePassageEntry> passages = [
    // --- ORIGINES & PATRIARCHES ---
    BiblePassageEntry(
      reference: 'Genèse 1:1',
      livre: 'Genèse',
      texteVerset: '« Au commencement, Dieu créa les cieux et la terre. » (Genèse 1:1, LSG 1910)',
      contextePassage: 'Genèse 1:1-5 — La terre était informe et vide ; l\'Esprit de Dieu se mouvait au-dessus des eaux. Dieu dit : « Que la lumière soit ! » Et la lumière fut.',
      commentaire: 'Ce verset fondateur affirme que l\'univers n\'est ni éternel ni le fruit du hasard : il tire son origine de la Parole souveraine de Dieu. La création ordonnée prépare la communion entre Dieu et l\'humanité.',
    ),
    BiblePassageEntry(
      reference: 'Genèse 2:7-22',
      livre: 'Genèse',
      texteVerset: '« L\'Éternel Dieu forma l\'homme de la poussière de la terre, il souffla dans ses narines un souffle de vie et l\'homme devint un être vivant. » (Genèse 2:7, LSG 1910)',
      contextePassage: 'Genèse 2:7-25 — Dieu place l\'homme dans le jardin d\'Éden pour le cultiver et le garder, puis forme la femme à partir de sa côte pour être son vis-à-vis.',
      commentaire: 'L\'être humain unit matière (« poussière ») et souffle divin. Le mariage est institué par Dieu dès l\'origine comme une alliance d\'aide mutuelle et d\'unité.',
    ),
    BiblePassageEntry(
      reference: 'Genèse 6:14',
      livre: 'Genèse',
      texteVerset: '« Fais-toi une arche de bois de gopher ; tu disposeras cette arche en cellules, et tu l\'enduiras de poix en dedans et en dehors. » (Genèse 6:14, LSG 1910)',
      contextePassage: 'Genèse 6:9-22 — Noé était un homme juste et intègre dans son temps. Face à la corruption de la terre, Dieu annonce le déluge et établit son alliance avec Noé.',
      commentaire: 'L\'obéissance patiente de Noé pendant de longues années illustre la foi qui agit avant de voir (Hébreux 11:7). L\'arche annonce le salut que Dieu offre à ceux qui répondent à son appel.',
    ),
    BiblePassageEntry(
      reference: 'Genèse 12:1-4',
      livre: 'Genèse',
      texteVerset: '« L\'Éternel dit à Abram : Va-t\'en de ton pays, de ta patrie, et de la maison de ton père, dans le pays que je te montrerai. » (Genèse 12:1, LSG 1910)',
      contextePassage: 'Genèse 12:1-7 — Dieu promet de faire d\'Abram une grande nation et de bénir en lui toutes les familles de la terre. Abram partit, comme l\'Éternel le lui avait dit.',
      commentaire: 'L\'appel d\'Abraham marque le début de l\'histoire du salut à travers un peuple choisi pour bénir toutes les nations. La promesse s\'accomplit pleinement en Jésus-Christ (Galates 3:8).',
    ),
    BiblePassageEntry(
      reference: 'Genèse 28:10-15',
      livre: 'Genèse',
      texteVerset: '« Je suis avec toi, je te garderai partout où tu iras, et je te ramènerai dans ce pays ; car je ne t\'abandonnerai point, que je n\'aie exécuté ce que je te dis. » (Genèse 28:15, LSG 1910)',
      contextePassage: 'Genèse 28:10-22 — En fuite vers Charan, Jacob rêve d\'une échelle reliant la terre et le ciel sur laquelle montent et descendent les anges de Dieu, à Béthel.',
      commentaire: 'Même lorsque Jacob est fragile et isolé, Dieu renouvelle l\'alliance d\'Abraham et lui promet sa présence constante. Jésus reprendra l\'image de cette échelle en Jean 1:51.',
    ),
    BiblePassageEntry(
      reference: 'Genèse 41:38-41',
      livre: 'Genèse',
      texteVerset: '« Pharaon dit à ses serviteurs : Trouverions-nous un homme comme celui-ci, ayant en lui l\'esprit de Dieu ? » (Genèse 41:38, LSG 1910)',
      contextePassage: 'Genèse 41:37-45 — Après des années d\'injustice en prison, Joseph interprète les songes de Pharaon et propose un plan sage pour les sept années d\'abondance et les sept années de famine.',
      commentaire: 'La fidélité de Joseph dans l\'épreuve prépare son élévation au service de tout un peuple. Comme il le dira à ses frères (Genèse 50:20), Dieu change le mal en bien pour sauver de nombreuses vies.',
    ),

    // --- DÉLIVRANCE & ROIS / PROPHÈTES ---
    BiblePassageEntry(
      reference: 'Exode 3:10',
      livre: 'Exode',
      texteVerset: '« Maintenant, va, je t\'enverrai auprès de Pharaon, et tu feras sortir d\'Égypte mon peuple, les enfants d\'Israël. » (Exode 3:10, LSG 1910)',
      contextePassage: 'Exode 3:1-15 — Au mont Horeb, Dieu apparaît à Moïse dans un buisson ardent qui ne se consume point, se révèle comme « JE SUIS CELUI QUI SUIS » et entend le cri de son peuple.',
      commentaire: 'Dieu n\'appelle pas Moïse parce qu\'il se sent capable, mais Il lui promet : « Je serai avec toi » (Exode 3:12). La mission repose sur la présence de Dieu.',
    ),
    BiblePassageEntry(
      reference: 'Exode 14:21-22',
      livre: 'Exode',
      texteVerset: '« Moïse étendit sa main sur la mer. Et l\'Éternel refoula la mer par un vent d\'orient, qui souffla avec impétuosité toute la nuit ; il mit la mer à sec, et les eaux se fendirent. » (Exode 14:21, LSG 1910)',
      contextePassage: 'Exode 14:13-31 — Coincé entre l\'armée de Pharaon et la mer Rouge, Israël reçoit l\'ordre d\'avancer ; Dieu ouvre un chemin à sec au milieu des eaux.',
      commentaire: 'La traversée de la mer Rouge devient dans toute l\'Écriture le modèle même de la délivrance divine : là où il n\'y a aucune issue humaine, Dieu ouvre une voie.',
    ),
    BiblePassageEntry(
      reference: 'Exode 20:1-17',
      livre: 'Exode',
      texteVerset: '« Je suis l\'Éternel, ton Dieu, qui t\'ai fait sortir du pays d\'Égypte, de la maison de servitude. Tu n\'auras pas d\'autres dieux devant ma face. » (Exode 20:2-3, LSG 1910)',
      contextePassage: 'Exode 20:1-21 — Au mont Sinaï, Dieu donne les Dix Commandements : les quatre premiers concernent la relation à Dieu, et les six suivants la relation au prochain.',
      commentaire: 'Avant de donner un seul ordre, Dieu rappelle la grâce : « Je t\'ai fait sortir d\'Égypte ». La Loi n\'est pas le moyen de gagner la liberté, mais le cadre de vie d\'un peuple déjà délivré.',
    ),
    BiblePassageEntry(
      reference: 'Josué 1:8',
      livre: 'Josué',
      texteVerset: '« Que ce livre de la loi ne s\'éloigne point de ta bouche ; médite-le jour et nuit, pour agir fidèlement selon tout ce qui y est écrit ; car c\'est alors que tu auras du succès dans tes entreprises, c\'est alors que tu réussiras. » (Josué 1:8, LSG 1910)',
      contextePassage: 'Josué 1:1-9 — Après la mort de Moïse, l\'Éternel encourage Josué à se fortifier et prendre courage pour conduire Israël en Terre promise.',
      commentaire: 'La méditation biblique n\'est pas une simple lecture intellectuelle : elle consiste à ruminer la Parole (« ne s\'éloigne point de ta bouche ») afin de la mettre en pratique avec confiance.',
    ),
    BiblePassageEntry(
      reference: '1 Samuel 17:45',
      livre: '1 Samuel',
      texteVerset: '« Tu marches contre moi avec l\'épée, la lance et le javelot ; et moi, je marche contre toi au nom de l\'Éternel des armées, du Dieu de l\'armée d\'Israël, que tu as insulté. » (1 Samuel 17:45, LSG 1910)',
      contextePassage: '1 Samuel 17:38-51 — Refusant l\'armure trop lourde de Saül, le jeune berger David affronte le géant Goliath avec une fronde et cinq pierres polies.',
      commentaire: 'La victoire de David ne vient pas de ses armes mais de sa certitude que « l\'Éternel ne sauve ni par l\'épée ni par la lance » (v. 47). Le combat appartient à Dieu.',
    ),
    BiblePassageEntry(
      reference: '1 Samuel 17:49',
      livre: '1 Samuel',
      texteVerset: '« David mit la main dans sa gibecière, y prit une pierre, et la lança avec sa fronde ; il frappa le Philistin au front, et la pierre s\'enfonça dans le front du Philistin, qui tomba le visage contre terre. » (1 Samuel 17:49, LSG 1910)',
      contextePassage: '1 Samuel 17:45-51 — Par un seul jet de fronde guidé par Dieu, David terrasse Goliath et délivre Israël de la crainte.',
      commentaire: 'Dieu utilise les outils simples de notre quotidien (le bâton et la fronde d\'un berger) lorsque le cœur s\'appuie pleinement sur Lui.',
    ),
    BiblePassageEntry(
      reference: '1 Rois 3:9',
      livre: '1 Rois',
      texteVerset: '« Accorde donc à ton serviteur un cœur intelligent pour juger ton peuple, pour discerner le bien du mal ! » (1 Rois 3:9, LSG 1910)',
      contextePassage: '1 Rois 3:5-14 — À Gabaon, Dieu propose à Salomon de demander ce qu\'il veut. Au lieu de la richesse ou de la gloire, le jeune roi demande la sagesse pour bien gouverner.',
      commentaire: 'Cette prière plaît à Dieu, qui lui accorde non seulement une sagesse exceptionnelle mais aussi ce qu\'il n\'avait pas demandé. Chercher d\'abord le Royaume de Dieu demeure un principe constant.',
    ),
    BiblePassageEntry(
      reference: 'Ésaïe 6:8',
      livre: 'Ésaïe',
      texteVerset: '« J\'entendis la voix du Seigneur, disant : Qui enverrai-je, et qui marchera pour nous ? Je répondis : Me voici, envoie-moi. » (Ésaïe 6:8, LSG 1910)',
      contextePassage: 'Ésaïe 6:1-9 — Après avoir contemplé la sainteté de l\'Éternel et reçu la purification de ses lèvres par un charbon ardent, Ésaïe répond volontairement à l\'appel.',
      commentaire: 'La vision de la sainteté de Dieu conduit d\'abord à l\'humilité (« Malheur à moi ! »), puis au pardon, et enfin à la disponibilité pour la mission.',
    ),
    BiblePassageEntry(
      reference: 'Ésaïe 40:31',
      livre: 'Ésaïe',
      texteVerset: '« Mais ceux qui se confient en l\'Éternel renouvellent leur force. Ils prennent le vol comme les aigles ; ils courent, et ne se lassent point, ils marchent, et ne se fatiguent point. » (Ésaïe 40:31, LSG 1910)',
      contextePassage: 'Ésaïe 40:27-31 — À un peuple découragé qui pense que Dieu l\'a oublié, le prophète rappelle que le Créateur ne se fatigue jamais et donne de la force à celui qui est las.',
      commentaire: '« Se confier » signifie attendre Dieu avec espérance active. Même les jeunes gens chancellent par leurs propres forces, mais l\'Éternel soutient ceux qui s\'attendent à Lui.',
    ),

    // --- PSAUMES & PROVERBES ---
    BiblePassageEntry(
      reference: 'Psaume 1:2',
      livre: 'Psaumes',
      texteVerset: '« Mais qui trouve son plaisir dans la loi de l\'Éternel, et qui la médite jour et nuit ! » (Psaume 1:2, LSG 1910)',
      contextePassage: 'Psaume 1:1-6 — Le premier psaume oppose deux voies : celle du juste, semblable à un arbre planté près d\'un courant d\'eau, et celle des méchants, semblables à la paille dispersée par le vent.',
      commentaire: 'La vraie bénédiction ne vient pas seulement de ce que l\'on évite, mais de la joie profonde trouvée dans la Parole de Dieu.',
    ),
    BiblePassageEntry(
      reference: 'Psaume 23:1',
      livre: 'Psaumes',
      texteVerset: '« L\'Éternel est mon berger : je ne manquerai de rien. » (Psaume 23:1, LSG 1910)',
      contextePassage: 'Psaume 23:1-6 — David, ancien berger, décrit Dieu comme le Berger qui conduit vers les eaux paisibles, restaure l\'âme et accompagne même dans la vallée de l\'ombre de la mort.',
      commentaire: 'Ce psaume est l\'un des plus consolants de toute la Bible : la sécurité du croyant repose sur la fidélité du Berger, et Jésus s\'identifiera Lui-même comme « le bon berger » (Jean 10:11).',
    ),
    BiblePassageEntry(
      reference: 'Psaume 37:5',
      livre: 'Psaumes',
      texteVerset: '« Recommande ton sort à l\'Éternel, mets en lui ta confiance, et il agira. » (Psaume 37:5, LSG 1910)',
      contextePassage: 'Psaume 37:1-7 — David exhorte les croyants à ne pas s\'irriter contre les méchants, mais à faire de l\'Éternel leurs délices et à garder le silence devant Lui.',
      commentaire: '« Recommander son sort » signifie littéralement « rouler son fardeau » sur l\'Éternel, comme on décharge une lourde charge sur quelqu\'un de plus fort.',
    ),
    BiblePassageEntry(
      reference: 'Psaume 103:2',
      livre: 'Psaumes',
      texteVerset: '« Mon âme, bénis l\'Éternel, et n\'oublie aucun de ses bienfaits ! » (Psaume 103:2, LSG 1910)',
      contextePassage: 'Psaume 103:1-5 — David énumère les bienfaits de Dieu : le pardon de toutes les iniquités, la guérison, la délivrance et le renouvellement de la jeunesse comme celle de l\'aigle.',
      commentaire: 'La gratitude est une discipline spirituelle : se souvenir des bontés passées de Dieu nourrit la foi pour les défis présents.',
    ),
    BiblePassageEntry(
      reference: 'Psaume 119:105',
      livre: 'Psaumes',
      texteVerset: '« Ta parole est une lampe à mes pieds, et une lumière sur mon sentier. » (Psaume 119:105, LSG 1910)',
      contextePassage: 'Psaume 119:105-112 — Le psalmiste avance dans un monde parfois sombre et hostile, mais les témoignages de Dieu demeurent la joie de son cœur.',
      commentaire: 'Dans l\'Antiquité, une petite lampe à huile n\'éclairait que les prochains pas devant soi : Dieu révèle suffisamment sa Parole pour faire le pas d\'obéissance d\'aujourd\'hui.',
    ),
    BiblePassageEntry(
      reference: 'Proverbes 2:6',
      livre: 'Proverbes',
      texteVerset: '« Car l\'Éternel donne la sagesse ; de sa bouche sortent la connaissance et l\'intelligence. » (Proverbes 2:6, LSG 1910)',
      contextePassage: 'Proverbes 2:1-8 — Le sage compare la recherche de la sagesse à celle d\'un trésor caché, tout en rappelant que sa source ultime est Dieu Lui-même.',
      commentaire: 'La connaissance biblique n\'est jamais un motif d\'orgueil, car elle est un don de Dieu destiné à nous faire marcher dans la droiture.',
    ),
    BiblePassageEntry(
      reference: 'Proverbes 3:5-6',
      livre: 'Proverbes',
      texteVerset: '« Confie-toi en l\'Éternel de tout ton cœur, et ne t\'appuie pas sur ta sagesse ; reconnais-le dans toutes tes voies, et il aplanira tes sentiers. » (Proverbes 3:5-6, LSG 1910)',
      contextePassage: 'Proverbes 3:1-8 — Un père instruit son fils sur la confiance totale en Dieu, loin de l\'autosuffisance.',
      commentaire: 'Reconnaître Dieu dans toutes ses voies implique de Le consulter et de Lui soumettre chaque décision — familiale, professionnelle ou spirituelle.',
    ),
    BiblePassageEntry(
      reference: 'Proverbes 16:9',
      livre: 'Proverbes',
      texteVerset: '« Le cœur de l\'homme médite sa voie, mais c\'est l\'Éternel qui dirige ses pas. » (Proverbes 16:9, LSG 1910)',
      contextePassage: 'Proverbes 16:1-9 — Plusieurs proverbes rappellent que l\'homme prépare des projets, mais que l\'accomplissement appartient à la souveraineté bienveillante de Dieu.',
      commentaire: 'Planifier est sage et responsable, mais la paix du croyant vient de sa confiance dans la direction finale de Dieu.',
    ),

    // --- LES ÉVANGILES ---
    BiblePassageEntry(
      reference: 'Matthieu 5:14',
      livre: 'Matthieu',
      texteVerset: '« Vous êtes la lumière du monde. Une ville située sur une montagne ne peut être cachée. » (Matthieu 5:14, LSG 1910)',
      contextePassage: 'Matthieu 5:13-16 — Dans le Sermon sur la montagne, Jésus appelle ses disciples sel de la terre et lumière du monde, afin que leurs bonnes œuvres glorifient le Père.',
      commentaire: 'Comme la lune reflète la lumière du soleil, les disciples reflètent la lumière du Christ au cœur de leur quartier, de leur famille et de leur travail.',
    ),
    BiblePassageEntry(
      reference: 'Matthieu 6:33',
      livre: 'Matthieu',
      texteVerset: '« Cherchez premièrement le royaume et la justice de Dieu ; et toutes ces choses vous seront données par-dessus. » (Matthieu 6:33, LSG 1910)',
      contextePassage: 'Matthieu 6:25-34 — Jésus invite ses auditeurs à observer les oiseaux du ciel et les lis des champs pour se libérer de l\'inquiétude matérielle.',
      commentaire: 'Mettre Dieu à la première place réordonne toutes nos priorités et guérit l\'angoisse du lendemain.',
    ),
    BiblePassageEntry(
      reference: 'Matthieu 16:16',
      livre: 'Matthieu',
      texteVerset: '« Simon Pierre répondit : Tu es le Christ, le Fils du Dieu vivant. » (Matthieu 16:16, LSG 1910)',
      contextePassage: 'Matthieu 16:13-19 — À Césarée de Philippe, Jésus demande à ses disciples qui Il est. Pierre prononce la confession fondamentale de la foi chrétienne.',
      commentaire: 'Jésus précise que cette révélation ne vient ni de la chair ni du sang, mais du Père céleste. Toute l\'Église est bâtie sur cette vérité : Jésus est le Christ, le Fils du Dieu vivant.',
    ),
    BiblePassageEntry(
      reference: 'Matthieu 28:19',
      livre: 'Matthieu',
      texteVerset: '« Allez, faites de toutes les nations des disciples, les baptisant au nom du Père, du Fils et du Saint-Esprit, et enseignez-leur à observer tout ce que je vous ai prescrit. » (Matthieu 28:19-20, LSG 1910)',
      contextePassage: 'Matthieu 28:16-20 — Sur une montagne de Galilée, Jésus ressuscité reçoit tout pouvoir et confie la Grande Commission aux onze disciples, avec la promesse : « Je suis avec vous tous les jours ».',
      commentaire: 'Le cœur de l\'ordre missionnaire n\'est pas seulement d\'annoncer, mais de « faire des disciples » en enseignant la Parole et en comptant sur la présence constante de Christ.',
    ),
    BiblePassageEntry(
      reference: 'Marc 4:39',
      livre: 'Marc',
      texteVerset: '« S\'étant réveillé, il menaça le vent, et dit à la mer : Silence ! tais-toi ! Et le vent cessa, et il y eut un grand calme. » (Marc 4:39, LSG 1910)',
      contextePassage: 'Marc 4:35-41 — Pendant une violente tempête sur la mer de Galilée, les disciples paniquent tandis que Jésus dort à la poupe. Il apaise la mer d\'une parole.',
      commentaire: 'Ce miracle révèle l\'autorité divine de Jésus sur les forces de la nature et invite les disciples à passer de la peur à la foi.',
    ),
    BiblePassageEntry(
      reference: 'Luc 2:4-11',
      livre: 'Luc',
      texteVerset: '« C\'est qu\'aujourd\'hui, dans la ville de David, il vous est né un Sauveur, qui est le Christ, le Seigneur. » (Luc 2:11, LSG 1910)',
      contextePassage: 'Luc 2:1-14 — Joseph et Marie se rendent à Bethléem pour le recensement. Jésus naît dans l\'humilité d\'une crèche, et les anges annoncent la bonne nouvelle aux bergers.',
      commentaire: 'L\'accomplissement de Michée 5:1 à Bethléem montre la fidélité des prophéties et l\'humilité d\'un Sauveur venu pour tous, à commencer par les plus simples.',
    ),
    BiblePassageEntry(
      reference: 'Luc 10:30-37',
      livre: 'Luc',
      texteVerset: '« Mais un Samaritain, qui voyageait, étant venu là, fut ému de compassion lorsqu\'il le vit. » (Luc 10:33, LSG 1910)',
      contextePassage: 'Luc 10:25-37 — En réponse à un docteur de la loi qui demandait « Qui est mon prochain ? », Jésus raconte la parabole du bon Samaritain sur la route de Jérusalem à Jéricho.',
      commentaire: 'Jésus renverse les barrières ethniques et religieuses : le véritable prochain est celui qui pratique la miséricorde de manière concrète.',
    ),
    BiblePassageEntry(
      reference: 'Jean 3:16',
      livre: 'Jean',
      texteVerset: '« Car Dieu a tant aimé le monde qu\'il a donné son Fils unique, afin que quiconque croit en lui ne périsse point, mais qu\'il ait la vie éternelle. » (Jean 3:16, LSG 1910)',
      contextePassage: 'Jean 3:1-21 — Lors d\'un entretien nocturne avec Nicodème, chef des Juifs, Jésus explique la nécessité de la nouvelle naissance par l\'Esprit et révèle le cœur du salut.',
      commentaire: 'Souvent appelé « l\'Évangile en miniature », ce verset montre que le salut prend sa source dans l\'amour de Dieu, s\'accomplit par le don de Christ et se reçoit par la foi.',
    ),
    BiblePassageEntry(
      reference: 'Jean 14:6',
      livre: 'Jean',
      texteVerset: '« Jésus lui dit : Je suis le chemin, la vérité, et la vie. Nul ne vient au Père que par moi. » (Jean 14:6, LSG 1910)',
      contextePassage: 'Jean 14:1-7 — La veille de sa crucifixion, Jésus rassure ses disciples troublés et répond à Thomas qui demande comment connaître le chemin vers le Père.',
      commentaire: 'Jésus ne montre pas seulement une voie : Il est Lui-même le Chemin qui mène à Dieu, la Vérité qui éclaire et la Vie qui renouvelle.',
    ),

    // --- ACTES & ÉPÎTRES ---
    BiblePassageEntry(
      reference: 'Actes 2:1-4',
      livre: 'Actes',
      texteVerset: '« Et ils furent tous remplis du Saint-Esprit, et se mirent à parler en d\'autres langues, selon que l\'Esprit leur donnait de s\'exprimer. » (Actes 2:4, LSG 1910)',
      contextePassage: 'Actes 2:1-13 — Cinquante jours après la Pâque, les disciples réunis d\'un commun accord à Jérusalem reçoivent la promesse du Père : le Saint-Esprit descend avec un bruit de vent impétueux et des langues de feu.',
      commentaire: 'La Pentecôte inaugure le temps de l\'Église et accomplit la prophétie de Joël : les disciples reçoivent la puissance nécessaire pour être témoins jusqu\'aux extrémités de la terre.',
    ),
    BiblePassageEntry(
      reference: 'Actes 2:42',
      livre: 'Actes',
      texteVerset: '« Ils persévéraient dans l\'enseignement des apôtres, dans la communion fraternelle, dans la fraction du pain, et dans les prières. » (Actes 2:42, LSG 1910)',
      contextePassage: 'Actes 2:41-47 — Après la prédication de Pierre, environ trois mille âmes sont ajoutées à l\'Église et forment une communauté joyeuse, généreuse et unie.',
      commentaire: 'Ce verset décrit les quatre piliers durables d\'une Église vivante : la Parole enseignée, l\'amour fraternel, la Cène et la prière persévérante.',
    ),
    BiblePassageEntry(
      reference: 'Actes 9:15',
      livre: 'Actes',
      texteVerset: '« Mais le Seigneur lui dit : Va, car cet homme est un instrument que j\'ai choisi, pour porter mon nom devant les nations, devant les rois, et devant les fils d\'Israël. » (Actes 9:15, LSG 1910)',
      contextePassage: 'Actes 9:1-20 — Sur le chemin de Damas, Saul, persécuteur de l\'Église, rencontre Jésus ressuscité. Le Seigneur envoie Ananias prier pour lui afin qu\'il recouvre la vue.',
      commentaire: 'La conversion de Paul témoigne de la grâce souveraine capable de transformer un adversaire acharné en grand apôtre des nations.',
    ),
    BiblePassageEntry(
      reference: 'Actes 13:2-3',
      livre: 'Actes',
      texteVerset: '« Pendant qu\'ils servaient le Seigneur dans leur ministère et qu\'ils jeûnaient, le Saint-Esprit dit : Mettez-moi à part Barnabas et Saul pour l\'œuvre à laquelle je les ai appelés. » (Actes 13:2, LSG 1910)',
      contextePassage: 'Actes 13:1-4 — Dans l\'Église multiculturelle d\'Antioche, les responsables jeûnent, prient et imposent les mains à Barnabas et Saul avant leur premier voyage missionnaire.',
      commentaire: 'La mission de l\'Église naît dans la prière communautaire, le discernement de l\'Esprit et l\'envoi fraternel.',
    ),
    BiblePassageEntry(
      reference: 'Romains 8:28',
      livre: 'Romains',
      texteVerset: '« Nous savons, du reste, que toutes choses concourent au bien de ceux qui aiment Dieu, de ceux qui sont appelés selon son dessein. » (Romains 8:28, LSG 1910)',
      contextePassage: 'Romains 8:26-39 — Au cœur des souffrances présentes, l\'Esprit intercède pour les croyants et rien ne peut les séparer de l\'amour de Dieu manifesté en Jésus-Christ.',
      commentaire: 'Ce verset ne dit pas que toute situation est bonne en elle-même, mais que Dieu tisse même les épreuves pour conformer les siens à l\'image de son Fils (v. 29).',
    ),
    BiblePassageEntry(
      reference: 'Romains 12:12',
      livre: 'Romains',
      texteVerset: '« Réjouissez-vous en espérance. Soyez patients dans l\'affliction. Persévérez dans la prière. » (Romains 12:12, LSG 1910)',
      contextePassage: 'Romains 12:9-21 — Paul décrit la vie pratique transformée par l\'Évangile : amour sincère, zèle, hospitalité et victoire sur le mal par le bien.',
      commentaire: 'Trois attitudes complémentaires soutiennent le disciple : le regard tourné vers l\'espérance, la patience dans l\'épreuve et la constance dans la prière.',
    ),
    BiblePassageEntry(
      reference: '1 Corinthiens 10:13',
      livre: '1 Corinthiens',
      texteVerset: '« Aucune tentation ne vous est survenue qui n\'ait été humaine, et Dieu, qui est fidèle, ne permettra pas que vous soyez tentés au delà de vos forces ; mais avec la tentation il préparera aussi le moyen d\'en sortir, afin que vous puissiez la supporter. » (1 Corinthiens 10:13, LSG 1910)',
      contextePassage: '1 Corinthiens 10:1-14 — Rappelant les épreuves d\'Israël au désert, Paul met en garde contre l\'excès de confiance tout en consolant les croyants fidèles.',
      commentaire: 'La fidélité de Dieu garantit toujours une issue : jamais le croyant n\'est condamné à céder au péché.',
    ),
    BiblePassageEntry(
      reference: '1 Corinthiens 13:4',
      livre: '1 Corinthiens',
      texteVerset: '« La charité est patiente, elle est pleine de bonté ; la charité n\'est point envieuse ; la charité ne se vante point, elle ne s\'enfle point d\'orgueil. » (1 Corinthiens 13:4, LSG 1910)',
      contextePassage: '1 Corinthiens 13:1-13 — Au milieu de son enseignement sur les dons spirituels (ch. 12 et 14), Paul montre la « voie par excellence » : sans l\'amour (agapè), même les dons les plus spectaculaires ne sont rien.',
      commentaire: 'Dans Louis Segond 1910, « charité » traduit le grec agapè (amour désintéressé et fidèle). Il commence par deux vertus actives envers le prochain : la patience qui supporte et la bonté qui sert.',
    ),
    BiblePassageEntry(
      reference: '2 Corinthiens 5:17',
      livre: '2 Corinthiens',
      texteVerset: '« Si quelqu\'un est en Christ, il est une nouvelle créature. Les choses anciennes sont passées ; voici, toutes choses sont devenues nouvelles. » (2 Corinthiens 5:17, LSG 1910)',
      contextePassage: '2 Corinthiens 5:14-21 — L\'amour de Christ presse les croyants à vivre non plus pour eux-mêmes, mais pour Celui qui est mort et ressuscité pour eux, en ambassadeurs de la réconciliation.',
      commentaire: 'La foi en Christ ne se résume pas à une réforme morale extérieure : c\'est une nouvelle création opérée par Dieu.',
    ),
    BiblePassageEntry(
      reference: '2 Corinthiens 12:9',
      livre: '2 Corinthiens',
      texteVerset: '« Et il m\'a dit : Ma grâce te suffit, car ma puissance s\'accomplit dans la faiblesse. » (2 Corinthiens 12:9, LSG 1910)',
      contextePassage: '2 Corinthiens 12:7-10 — Paul prie trois fois pour être délivré d\'une écharde dans la chair ; le Seigneur répond en lui révélant la suffisance de sa grâce.',
      commentaire: 'Lorsque nos limites apparaissent, la puissance de Christ devient visible sans que l\'orgueil humain puisse s\'en attribuer le mérite.',
    ),
    BiblePassageEntry(
      reference: 'Galates 5:22',
      livre: 'Galates',
      texteVerset: '« Mais le fruit de l\'Esprit, c\'est l\'amour, la joie, la paix, la patience, la bonté, la bénignité, la fidélité, la douceur, la tempérance. » (Galates 5:22, LSG 1910)',
      contextePassage: 'Galates 5:16-25 — Paul oppose les œuvres de la chair, multiples et destructrices, au fruit unique mais riche à neuf facettes que le Saint-Esprit produit dans une vie qui marche avec Lui.',
      commentaire: 'Noter le singulier : « le fruit » (et non les fruits) : ces neuf qualités forment un ensemble harmonieux centré sur l\'amour, à l\'image du caractère de Jésus.',
    ),
    BiblePassageEntry(
      reference: 'Galates 6:2',
      livre: 'Galates',
      texteVerset: '« Portez les fardeaux les uns des autres, et vous accomplirez ainsi la loi de Christ. » (Galates 6:2, LSG 1910)',
      contextePassage: 'Galates 6:1-5 — Paul invite les croyants spirituels à relever avec douceur celui qui est tombé et à pratiquer l\'entraide fraternelle.',
      commentaire: 'La « loi de Christ » est la loi de l\'amour : s\'entraider dans les épreuves lourdes tout en assumant chacun sa responsabilité personnelle devant Dieu (v. 5).',
    ),
    BiblePassageEntry(
      reference: 'Éphésiens 2:8-9',
      livre: 'Éphésiens',
      texteVerset: '« Car c\'est par la grâce que vous êtes sauvés, par le moyen de la foi. Et cela ne vient pas de vous, c\'est le don de Dieu. Ce n\'est point par les œuvres, afin que personne ne se glorifie. » (Éphésiens 2:8-9, LSG 1910)',
      contextePassage: 'Éphésiens 2:1-10 — Morts par nos offenses, nous avons été rendus vivants avec Christ par grâce, et créés en Jésus-Christ pour de bonnes œuvres préparées d\'avance.',
      commentaire: 'Les bonnes œuvres ne sont pas la cause du salut, mais son fruit naturel : on ne travaille pas pour obtenir le salut, on sert parce qu\'on est sauvé.',
    ),
    BiblePassageEntry(
      reference: 'Éphésiens 6:11',
      livre: 'Éphésiens',
      texteVerset: '« Revêtez-vous de toutes les armes de Dieu, afin de pouvoir tenir ferme contre les ruses du diable. » (Éphésiens 6:11, LSG 1910)',
      contextePassage: 'Éphésiens 6:10-18 — Paul détaille l\'armure spirituelle du croyant : vérité, justice, zèle de l\'Évangile de paix, bouclier de la foi, casque du salut et épée de l\'Esprit (la Parole de Dieu).',
      commentaire: 'La seule arme offensive nommée dans ce passage est la Parole de Dieu accompagnée par la prière persévérante.',
    ),
    BiblePassageEntry(
      reference: 'Philippiens 4:6-7',
      livre: 'Philippiens',
      texteVerset: '« Ne vous inquiétez de rien ; mais en toute chose faites connaître vos besoins à Dieu par des prières et des supplications, avec des actions de grâces. Et la paix de Dieu, qui surpasse toute intelligence, gardera vos cœurs et vos pensées en Jésus-Christ. » (Philippiens 4:6-7, LSG 1910)',
      contextePassage: 'Philippiens 4:4-9 — Écrivant depuis une prison, Paul exhorte l\'Église de Philippes à la joie constante et à la confiance paisible.',
      commentaire: 'La prière accompagnée de reconnaissance (« actions de grâces ») agit comme une sentinelle qui garde le cœur et l\'esprit contre l\'anxiété.',
    ),
    BiblePassageEntry(
      reference: 'Philippiens 4:13',
      livre: 'Philippiens',
      texteVerset: '« Je puis tout par celui qui me fortifie. » (Philippiens 4:13, LSG 1910)',
      contextePassage: 'Philippiens 4:10-13 — Paul vient de dire qu\'il a appris à être content dans l\'abondance comme dans la disette.',
      commentaire: 'Dans son contexte exact, ce verset parle de la force que Christ donne pour rester fidèle et content aussi bien dans le manque que dans la prospérité.',
    ),
    BiblePassageEntry(
      reference: 'Colossiens 3:13',
      livre: 'Colossiens',
      texteVerset: '« Supportez-vous les uns les autres, et, si l\'un a sujet de se plaindre de l\'autre, pardonnez-vous réciproquement. De même que Christ vous a pardonné, pardonnez-vous aussi. » (Colossiens 3:13, LSG 1910)',
      contextePassage: 'Colossiens 3:12-17 — Paul appelle les élus de Dieu à se revêtir de compassion, de bonté, d\'humilité, de douceur, de patience et par-dessus tout de charité.',
      commentaire: 'La mesure et la force du pardon chrétien ne viennent pas de nos émotions, mais du pardon déjà reçu de Christ.',
    ),
    BiblePassageEntry(
      reference: '2 Timothée 1:7',
      livre: '2 Timothée',
      texteVerset: '« Car ce n\'est pas un esprit de timidité que Dieu nous a donné, mais un esprit de force, d\'amour et de sagesse. » (2 Timothée 1:7, LSG 1910)',
      contextePassage: '2 Timothée 1:3-8 — Paul encourage son jeune collaborateur Timothée à ranimer le don de Dieu et à ne pas avoir honte du témoignage du Seigneur.',
      commentaire: 'L\'Esprit Saint équilibre toujours la force (courage), l\'amour (bienveillance) et la sagesse (maîtrise de soi et discernement).',
    ),
    BiblePassageEntry(
      reference: '2 Timothée 3:16',
      livre: '2 Timothée',
      texteVerset: '« Toute Écriture est inspirée de Dieu, et utile pour enseigner, pour convaincre, pour corriger, pour instruire dans la justice. » (2 Timothée 3:16, LSG 1910)',
      contextePassage: '2 Timothée 3:14-17 — Face aux temps difficiles, Paul rappelle à Timothée les saintes lettres qu\'il connaît depuis l\'enfance et qui rendent l\'homme de Dieu accompli pour toute bonne œuvre.',
      commentaire: '« Inspirée de Dieu » (littéralement « soufflée par Dieu ») fonde l\'autorité et l\'utilité pratique de toute la Bible pour former le disciple.',
    ),
    BiblePassageEntry(
      reference: 'Hébreux 10:24',
      livre: 'Hébreux',
      texteVerset: '« Veillons les uns sur les autres, pour nous exciter à la charité et aux bonnes œuvres. » (Hébreux 10:24, LSG 1910)',
      contextePassage: 'Hébreux 10:19-25 — Après avoir montré l\'accès libre au sanctuaire par le sang de Jésus, l\'auteur exhorte à ne pas abandonner l\'assemblée mais à s\'encourager mutuellement.',
      commentaire: 'La foi chrétienne ne se vit pas de façon isolée : nous avons besoin les uns des autres pour rester fervents dans l\'amour et le service.',
    ),
    BiblePassageEntry(
      reference: 'Hébreux 11:1',
      livre: 'Hébreux',
      texteVerset: '« Or la foi est une ferme assurance des choses qu\'on espère, une démonstration de celles qu\'on ne voit point. » (Hébreux 11:1, LSG 1910)',
      contextePassage: 'Hébreux 11:1-6 — Ce chapitre célèbre les témoins de la foi depuis Abel, Énoch, Noé, Abraham et Moïse jusqu\'aux prophètes.',
      commentaire: 'La foi biblique n\'est pas un saut aveugle dans le vide : c\'est une confiance solide appuyée sur la fidélité de Celui qui a promis.',
    ),
    BiblePassageEntry(
      reference: 'Hébreux 12:1-2',
      livre: 'Hébreux',
      texteVerset: '« Courons avec persévérance dans la carrière qui nous est ouverte, ayant les regards sur Jésus, le chef et le consommateur de la foi. » (Hébreux 12:1-2, LSG 1910)',
      contextePassage: 'Hébreux 12:1-3 — Entourés d\'une grande nuée de témoins (ch. 11), les croyants sont invités à rejeter tout fardeau et le péché qui les enveloppe facilement.',
      commentaire: 'La vie chrétienne est comparée à une course d\'endurance où la persévérance vient en gardant les yeux fixés sur Jésus.',
    ),
    BiblePassageEntry(
      reference: 'Jacques 1:12',
      livre: 'Jacques',
      texteVerset: '« Heureux l\'homme qui supporte patiemment la tentation ; car, après avoir été éprouvé, il recevra la couronne de vie, que le Seigneur a promise à ceux qui l\'aiment. » (Jacques 1:12, LSG 1910)',
      contextePassage: 'Jacques 1:2-15 — Jacques encourage les croyants dispersés à considérer les diverses épreuves comme un sujet de joie, car elles produisent la patience et la maturité.',
      commentaire: 'La persévérance dans l\'épreuve révèle un amour sincère pour Dieu et reçoit la promesse de la couronne de vie.',
    ),
    BiblePassageEntry(
      reference: 'Jacques 1:17',
      livre: 'Jacques',
      texteVerset: '« Toute grâce excellente et tout don parfait descendent d\'en haut, du Père des lumières, chez lequel il n\'y a ni changement ni ombre de variation. » (Jacques 1:17, LSG 1910)',
      contextePassage: 'Jacques 1:13-18 — Dieu ne tente personne au mal ; au contraire, tout bien véritable vient de Lui, immuable dans sa bonté.',
      commentaire: 'Ce verset nourrit une reconnaissance humble : talents, sagesse, santé et salut sont des dons qui viennent du Père céleste.',
    ),
    BiblePassageEntry(
      reference: '1 Pierre 4:10',
      livre: '1 Pierre',
      texteVerset: '« Comme de bons dispensateurs des diverses grâces de Dieu, que chacun de vous mette au service des autres le don qu\'il a reçu. » (1 Pierre 4:10, LSG 1910)',
      contextePassage: '1 Pierre 4:7-11 — Pierre rappelle l\'importance de la prière sobre, de l\'amour ardent qui couvre une multitude de péchés, de l\'hospitalité et du service désintéressé.',
      commentaire: 'Chaque croyant est un intendant (« dispensateur ») : un don spirituel n\'est jamais reçu pour soi-même mais pour édifier la communauté.',
    ),
    BiblePassageEntry(
      reference: '1 Pierre 5:7',
      livre: '1 Pierre',
      texteVerset: '« Et déchargez-vous sur lui de tous vos soucis, car lui-même prend soin de vous. » (1 Pierre 5:7, LSG 1910)',
      contextePassage: '1 Pierre 5:5-10 — Pierre exhorte à l\'humilité sous la puissante main de Dieu, tout en veillant avec sobriété contre l\'adversaire.',
      commentaire: 'L\'humilité véritable consiste à déposer activement ses inquiétudes devant Dieu parce qu\'Il veille personnellement sur chacun.',
    ),
    BiblePassageEntry(
      reference: '1 Jean 1:9',
      livre: '1 Jean',
      texteVerset: '« Si nous confessons nos péchés, il est fidèle et juste pour nous les pardonner, et pour nous purifier de toute iniquité. » (1 Jean 1:9, LSG 1910)',
      contextePassage: '1 Jean 1:5-10 — Dieu est lumière. Prétendre être sans péché nous trompe nous-mêmes, mais marcher dans la vérité ouvre la porte au pardon complet.',
      commentaire: 'Le pardon de Dieu s\'appuie sur sa fidélité à ses promesses et sa justice accomplie par le sacrifice de Jésus-Christ.',
    ),
    BiblePassageEntry(
      reference: '1 Jean 4:7',
      livre: '1 Jean',
      texteVerset: '« Bien-aimés, aimons nous les uns les autres ; car l\'amour est de Dieu, et quiconque aime est né de Dieu et connaît Dieu. » (1 Jean 4:7, LSG 1910)',
      contextePassage: '1 Jean 4:7-12 — L\'apôtre Jean enseigne que « Dieu est amour » et qu\'Il a manifesté cet amour en envoyant son Fils unique dans le monde.',
      commentaire: 'L\'amour fraternel n\'est pas un simple sentiment humain : c\'est le signe authentique d\'une vraie connaissance de Dieu.',
    ),
  ];

  /// Recherche un passage par référence exacte ou correspondance normalisée.
  static BiblePassageEntry? findPassage(String reference) {
    final norm = _normalize(reference);
    for (final p in passages) {
      if (_normalize(p.reference) == norm) return p;
    }
    // Recherche par préfixe (ex: "Matthieu 28:19-20" -> "Matthieu 28:19")
    for (final p in passages) {
      final pNorm = _normalize(p.reference);
      if (norm.startsWith(pNorm) || pNorm.startsWith(norm)) return p;
    }
    // Recherche par même livre + même chapitre (ex: "Genèse 1:27" -> "Genèse 1:1")
    final chapterKey = _bookAndChapter(reference);
    if (chapterKey != null) {
      for (final p in passages) {
        if (_bookAndChapter(p.reference) == chapterKey) return p;
      }
    }
    return null;
  }

  /// Retrouve le livre biblique correspondant à une référence (ex: "Psaume 23:1" -> Psaumes).
  static BibleBookInfo? findBook(String reference) {
    final normRef = _normalize(reference);
    for (final b in allBooks) {
      final bNorm = _normalize(b.nom);
      if (normRef.startsWith(bNorm)) return b;
      if (bNorm == 'psaumes' && normRef.startsWith('psaume')) return b;
      if (bNorm == 'esaie' && normRef.startsWith('esaie')) return b;
    }
    return null;
  }

  /// Tous les passages disponibles pour un livre donné.
  static List<BiblePassageEntry> passagesForBook(String bookName) {
    final norm = _normalize(bookName);
    return passages.where((p) => _normalize(p.livre) == norm).toList();
  }

  /// Recherche textuelle dans les passages (référence, livre, verset ou commentaire).
  static List<BiblePassageEntry> searchPassages(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return passages;
    return passages.where((p) {
      return _normalize(p.reference).contains(q) ||
          _normalize(p.livre).contains(q) ||
          _normalize(p.texteVerset).contains(q) ||
          _normalize(p.commentaire).contains(q);
    }).toList();
  }

  static String? _bookAndChapter(String ref) {
    final idx = ref.indexOf(':');
    if (idx <= 0) return null;
    return _normalize(ref.substring(0, idx));
  }

  static String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('ù', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ç', 'c')
        .replaceAll('œ', 'oe')
        .trim();
  }
}
