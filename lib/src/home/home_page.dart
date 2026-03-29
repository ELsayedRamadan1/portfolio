import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../providers/theme_provider.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../widgets/parallax_image.dart';

class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({super.key});

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollProgressNotifier = ValueNotifier(0.0);
  final GlobalKey _homeKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();
  bool _isAvatarVisible = false;
  
  // Navigation
  int _activeSection = 0;
  final List<String> _sections = ['Home', 'About', 'Projects', 'Contact'];
  
  // Scroll positions
  late Map<int, GlobalKey> _sectionKeys;

  @override
  void initState() {
	super.initState();
	_sectionKeys = {
	  0: _homeKey,
	  1: _aboutKey,
	  2: _projectsKey,
	  3: _contactKey,
	};
	_scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
	_scrollController.removeListener(_onScroll);
	_scrollController.dispose();
	_scrollProgressNotifier.dispose();
	super.dispose();
  }

  void _onScroll() {
	if (!_scrollController.hasClients) return;
	final max = _scrollController.position.maxScrollExtent;
	if (max <= 0) return;
	final progress = (_scrollController.offset / max).clamp(0.0, 1.0);
	if ((progress - _scrollProgressNotifier.value).abs() > 0.01) {
	  _scrollProgressNotifier.value = progress;
	}

	final newAvatarVisible = _scrollController.offset < 100;
	if (newAvatarVisible != _isAvatarVisible) {
	  setState(() {
		_isAvatarVisible = newAvatarVisible;
	  });
	}
	
	_updateActiveSection();
  }
  
  void _updateActiveSection() {
	for (int i = 0; i < _sections.length; i++) {
	  final key = _sectionKeys[i];
	  if (key?.currentContext != null) {
		final renderBox = key?.currentContext?.findRenderObject() as RenderBox?;
		if (renderBox != null) {
		  final position = renderBox.localToGlobal(Offset.zero).dy;
		  if (position < MediaQuery.of(context).size.height / 2 && position > -renderBox.size.height) {
			if (_activeSection != i) {
			  setState(() {
				_activeSection = i;
			  });
			}
			break;
		  }
		}
	  }
	}
  }
  
  Future<void> _scrollToSection(int index) async {
	final key = _sectionKeys[index];
	if (key?.currentContext != null) {
	  final yOffset = (key?.currentContext?.findRenderObject() as RenderBox?)?.localToGlobal(Offset.zero).dy ?? 0;
	  await _scrollController.animateTo(
		_scrollController.offset + yOffset - 100,
		duration: const Duration(milliseconds: 800),
		curve: Curves.easeInOutCubic,
	  );
	}
  }

  Future<void> _launchUrl(String url) async {
	try {
	  if (url.startsWith('mailto:')) {
		final email = url.replaceFirst('mailto:', '');
		final Uri emailUri = Uri(
		  scheme: 'mailto',
		  path: email,
		);
		await launchUrlString(emailUri.toString(), mode: LaunchMode.externalApplication);
	  } else {
		if (await canLaunchUrlString(url)) {
		  await launchUrlString(url, mode: LaunchMode.externalApplication);
		} else {
		  if (context.mounted) {
			ScaffoldMessenger.of(context).showSnackBar(
			  SnackBar(content: Text('Cannot open link: $url')),
			);
		  }
		}
	  }
	} catch (e) {
	  if (context.mounted) {
		ScaffoldMessenger.of(context).showSnackBar(
		  SnackBar(content: Text('Error: ${e.toString()}')),
		);
	  }
	}
  }

  @override
  Widget build(BuildContext context) {
	final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
	final isDark = Theme.of(context).brightness == Brightness.dark;

	final projects = <Map<String, dynamic>>[
	  {
		'id': 'deliswift',
		'name': 'Deliswift',
		'description': 'Delivery management app for shipments.',
		'tech': ['Flutter', 'Firebase', 'Maps'],
		'image': Icons.delivery_dining,
		'github': 'https://github.com/ELsayedRamadan1/my-delivery-app',
	  },
	  {
		'id': 'books',
		'name': 'Books Store',
		'description': 'Free book library for programming.',
		'tech': ['Flutter', 'Dart'],
		'image': Icons.book,
		'github': 'https://github.com/ELsayedRamadan1/Books-Store',
	  },
	  {
		'id': 'shopping',
		'name': 'Shopping Mall',
		'description': 'E-commerce mobile app.',
		'tech': ['Flutter', 'Bloc', 'API'],
		'image': Icons.shopping_cart,
		'github': 'https://github.com/ELsayedRamadan1/shopping_mall',
	  },
	  {
		'id': 'fatorty',
		'name': 'Fatorty – Invoice Management App',
		'description': 'App for managing invoices, clients, suppliers, and products. Supports PDF export and offline storage.',
		'tech': ['Flutter', 'Dart', 'Hive', 'Bloc/Cubit', 'Material Design 3', 'PDF', 'FL Chart'],
		'image': Icons.receipt,
		'github': 'https://github.com/ELsayedRamadan1/fatorty',
	  },
	  {
		'id': 'multiplication',
		'name': 'Multiplication Learning App',
		'description': 'Educational app for learning multiplication tables with teacher & student roles, quizzes, reports, and tracking.',
		'tech': ['Flutter', 'Dart', 'Firebase', 'Provider', 'Shared Preferences'],
		'image': Icons.calculate,
		'github': 'https://github.com/ELsayedRamadan1/multiplication-app',
	  },
	  {
		'id': 'dafter',
		'name': 'Dafter',
		'description': 'Offline notebook app with Hive and localization.',
		'tech': ['Flutter', 'Dart', 'hive_flutter', 'intl', 'build_runner'],
		'image': Icons.note,
		'github': 'https://github.com/ELsayedRamadan1/dafter',
	  },
	];

	return Scaffold(
	  appBar: AppBar(
		title: Text('Portfolio', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
		backgroundColor: isDark ? Colors.grey.shade900 : Colors.white,
		elevation: 0,
		actions: [
		  IconButton(
			icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
			onPressed: themeProvider.toggleTheme,
		  ),
		],
	  ),
	  drawer: Drawer(
		child: SafeArea(
		  child: Column(
			children: [
			  DrawerHeader(
				child: Column(
				  crossAxisAlignment: CrossAxisAlignment.start,
				  children: [
					CircleAvatar(radius: 36, backgroundImage: const AssetImage('assets/profile.jpg')),
					const SizedBox(height: 12),
					Text('Elsayed Ramadan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
				  ],
				),
			  ),
			  // Navigation items
			  ...List.generate(_sections.length, (index) {
				final label = _sections[index];
				return ListTile(
				  title: Text(label, style: GoogleFonts.poppins()),
				  selected: _activeSection == index,
				  selectedTileColor: isDark ? Colors.blue.shade900 : Colors.blue.shade50,
				  onTap: () {
					// mark active immediately for instant feedback
					setState(() {
					  _activeSection = index;
					});
					Navigator.of(context).pop();
					_scrollToSection(index);
				  },
				);
			  })
			],
		  ),
		),
	  ),
	  body: Stack(
		children: [
		  // animated gradient
		  AnimatedContainer(
			duration: const Duration(milliseconds: 300),
			decoration: BoxDecoration(
			  gradient: LinearGradient(
				colors: isDark
					? [Colors.black, Colors.indigo.shade900]
					: [Colors.lightBlue.shade50, Colors.white],
				begin: Alignment.topLeft,
				end: Alignment.bottomRight,
			  ),
			),
		  ),
		  // parallax overlay
		  Positioned.fill(
			child: ParallaxBackground(
			  controller: _scrollController,
			  depth: 0.25,
			  child: Container(color: Colors.transparent),
			),
		  ),
		  CustomScrollView(
			controller: _scrollController,
			physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
			slivers: [
			  SliverToBoxAdapter(child: _hero()),
			  SliverToBoxAdapter(child: _aboutSection()),
			  SliverToBoxAdapter(
				child: Container(
				  key: _projectsKey,
				  padding: const EdgeInsets.all(24),
				  child: Text('Projects', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87))
				)
			  ),
			  SliverList(
				delegate: SliverChildBuilderDelegate(
				  (context, index) {
					final p = projects[index];
					return Container(
					  margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
					  child: _projectCard(p),
					);
				  },
				  childCount: projects.length,
				),
			  ),
			  SliverToBoxAdapter(child: _contactSection()),
			],
		  ),
		  Positioned(top: 0, left: 0, right: 0, child: ValueListenableBuilder<double>(valueListenable: _scrollProgressNotifier, builder: (context, value, _) => LinearProgressIndicator(value: value, backgroundColor: Colors.transparent)))
		],
	  ),
	);
  }

  Widget _hero() {
	return Container(
	  key: _homeKey,
	  padding: const EdgeInsets.symmetric(vertical: 80),
	  alignment: Alignment.center,
	  child: Column(mainAxisSize: MainAxisSize.min, children: [
		Container(
		  decoration: BoxDecoration(
			shape: BoxShape.circle,
			border: Border.all(color: Colors.blueAccent, width: 4),
			boxShadow: [
			  BoxShadow(
				color: Colors.black26,
				blurRadius: 15,
				spreadRadius: 3,
				offset: const Offset(0, 5),
			  ),
			],
		  ),
		  child: AnimatedOpacity(
			opacity: _isAvatarVisible ? 1.0 : 0.0,
			duration: const Duration(milliseconds: 250),
			child: CircleAvatar(
			  radius: 100,
			  backgroundImage: const AssetImage('assets/profile.jpg'),
			),
		  ),
		),
		const SizedBox(height: 12),
		AnimatedTextKit(
		  animatedTexts: [
			ColorizeAnimatedText(
			  'Elsayed Ramadan Ibrahim',
			  textStyle: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold),
			  colors: [
				Colors.blue,
				Colors.purple,
				Colors.red,
				Colors.orange,
				Colors.yellow,
				Colors.green,
				Colors.blue,
			  ],
			),
		  ],
		  totalRepeatCount: 10,
		  pause: const Duration(milliseconds: 1000),
		),
		const SizedBox(height: 8),
		AnimatedTextKit(
		  animatedTexts: [
			TypewriterAnimatedText(
			  'Flutter Developer',
			  textStyle: GoogleFonts.poppins(fontSize: 18, color: Colors.blueAccent),
			  speed: const Duration(milliseconds: 100),
			),
			FadeAnimatedText(
			  'Mobile App Developer',
			  textStyle: GoogleFonts.poppins(fontSize: 18, color: Colors.purpleAccent),
			),
			ScaleAnimatedText(
			  'UI/UX Enthusiast',
			  textStyle: GoogleFonts.poppins(fontSize: 18, color: Colors.greenAccent),
			),
		  ],
		  totalRepeatCount: 10,
		  pause: const Duration(milliseconds: 1000),
		),
	  ]),
	);
  }

  Widget _aboutSection() {
	final isDark = Theme.of(context).brightness == Brightness.dark;
	return Container(
	  key: _aboutKey,
	  padding: const EdgeInsets.all(24),
	  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
		Text('About Me', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
		const SizedBox(height: 12),
		Text('Flutter Developer with 2+ years of experience. Proficient in Bloc, Provider, Firebase, Clean Architecture.', 
		  style: GoogleFonts.poppins(color: isDark ? Colors.grey.shade300 : Colors.black87, height: 1.6)
		),
		const SizedBox(height: 12),
		Wrap(spacing: 8, children: [
		  for (final s in ['Flutter', 'Dart', 'Bloc', 'Firebase', 'Hive']) 
			Chip(
			  label: Text(s, style: GoogleFonts.poppins(fontSize: 12)),
			  backgroundColor: isDark ? Colors.blue.shade900 : Colors.blue.shade100,
			  labelStyle: TextStyle(color: isDark ? Colors.blue.shade200 : Colors.blue.shade900),
			)
		])
	  ]),
	);
  }

  Widget _projectCard(Map<String, dynamic> p) {
	final isDark = Theme.of(context).brightness == Brightness.dark;
	return GestureDetector(
	  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProjectDetailPage(project: p))),
	  child: Card(
		elevation: 6,
		color: isDark ? Colors.grey.shade800 : Colors.white,
		shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
		child: Padding(
		  padding: const EdgeInsets.all(16),
		  child: SingleChildScrollView(
			child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
			  Container(
				padding: const EdgeInsets.all(8),
				decoration: BoxDecoration(
				  color: isDark ? Colors.blue.shade900 : Colors.blue.shade50,
				  borderRadius: BorderRadius.circular(8),
				),
				child: Icon(p['image'], size: 40, color: isDark ? Colors.blue.shade200 : Colors.blue),
			  ),
			  const SizedBox(height: 12),
			  Text(p['name'], style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16, color: isDark ? Colors.white : Colors.black87)),
			  const SizedBox(height: 8),
			  Text(p['description'], 
				style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700, height: 1.5), 
				maxLines: 3, 
				overflow: TextOverflow.ellipsis
			  ),
			  const SizedBox(height: 12),
			  Wrap(spacing: 6, children: [
				for (final t in (p['tech'] as List<String>)) 
				  Chip(
					label: Text(t, style: GoogleFonts.poppins(fontSize: 10)),
					backgroundColor: isDark ? Colors.purple.shade900 : Colors.purple.shade100,
					labelStyle: TextStyle(color: isDark ? Colors.purple.shade200 : Colors.purple.shade900),
				  )
			  ])
			]),
		  ),
		),
	  ),
	);
  }

  Widget _contactSection() {
	final isDark = Theme.of(context).brightness == Brightness.dark;
	return Container(
	  key: _contactKey,
	  padding: const EdgeInsets.all(24),
	  child: Column(children: [
		Text('Get In Touch', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
		const SizedBox(height: 12),
		Text('Let\'s connect and create something amazing together!', style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
		const SizedBox(height: 24),
		Row(mainAxisAlignment: MainAxisAlignment.center, children: [
		  _contactIconButton(FontAwesomeIcons.github, 'GitHub', isDark, Colors.grey, () => _launchUrl('https://github.com/ELsayedRamadan1')),
		  const SizedBox(width: 16),
		  _contactIconButton(FontAwesomeIcons.linkedin, 'LinkedIn', isDark, Colors.blue, () => _launchUrl('https://www.linkedin.com/in/elsayed-ramadan-87837a384/')),
		  const SizedBox(width: 16),
		  _contactIconButton(FontAwesomeIcons.whatsapp, 'WhatsApp', isDark, Colors.green, () => _launchUrl('https://wa.me/201128691384')),
		  const SizedBox(width: 16),
		  _contactIconButton(Icons.email, 'Email', isDark, Colors.red, () => _launchUrl('mailto:elsayedramadan149@gmail.com')),
		  const SizedBox(width: 16),
		  _contactIconButton(Icons.description, 'CV', isDark, Colors.orange, () => _launchUrl('https://drive.google.com/uc?export=download&id=17EKzFOv7BWyjsaU_d4C6RyhpF5AfGk9w')),
		])
	  ]),
	);
  }
  
  Widget _contactIconButton(IconData icon, String label, bool isDark, Color color, VoidCallback onPressed) {
	return Tooltip(
	  message: label,
	  child: Material(
		color: Colors.transparent,
		child: InkWell(
		  onTap: onPressed,
		  borderRadius: BorderRadius.circular(50),
		  child: Container(
			padding: const EdgeInsets.all(12),
			decoration: BoxDecoration(
			  color: isDark ? color.withAlpha(30) : color.withAlpha(20),
			  shape: BoxShape.circle,
			),
			child: Icon(icon, color: color, size: 24),
		  ),
		),
	  ),
	);
  }
}

class ProjectDetailPage extends StatelessWidget {
  final Map<String, dynamic> project;
  const ProjectDetailPage({super.key, required this.project});
  @override
  Widget build(BuildContext context) {
	return Scaffold(
	  appBar: AppBar(title: Text(project['name'])),
	  body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
		Center(child: Icon(project['image'], size: 100)),
		const SizedBox(height: 12),
		Text(project['name'], style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
		const SizedBox(height: 8),
		Text(project['description'], style: GoogleFonts.poppins()),
		const SizedBox(height: 12),
		Text('Technologies: ${(project['tech'] as List<String>).join(', ')}'),
		const SizedBox(height: 16),
		Row(mainAxisAlignment: MainAxisAlignment.center, children: [
		  if (project.containsKey('github')) ElevatedButton.icon(
			icon: const Icon(FontAwesomeIcons.github),
			label: const Text('GitHub'),
			onPressed: () => _launchUrl(context, project['github']),
		  ),
		  const SizedBox(width: 12),
		  if (project.containsKey('demo')) ElevatedButton.icon(
			icon: const Icon(Icons.play_arrow),
			label: const Text('Live Demo'),
			onPressed: () => _launchUrl(context, project['demo']),
		  ),
		])
	  ])),
	);
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
	try {
	  if (await canLaunchUrlString(url)) {
		await launchUrlString(url, mode: LaunchMode.externalApplication);
	  } else {
		if (context.mounted) {
		  ScaffoldMessenger.of(context).showSnackBar(
			SnackBar(content: Text('Cannot launch $url')),
		  );
		}
	  }
	} catch (e) {
	  if (context.mounted) {
		ScaffoldMessenger.of(context).showSnackBar(
		  SnackBar(content: Text('Error launching $url: $e')),
		);
	  }
	}
  }
}

