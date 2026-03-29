import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'home/home_page.dart';

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
	final themeProvider = Provider.of<ThemeProvider>(context);
	return MaterialApp(
	  debugShowCheckedModeBanner: false,
	  title: 'Elsayed Ramadan - Portfolio',
	  theme: ThemeData(
		colorScheme: ColorScheme.fromSeed(
		  seedColor: Colors.blue,
		  brightness: Brightness.light,
		),
		textTheme: GoogleFonts.poppinsTextTheme(),
		useMaterial3: true,
	  ),
	  darkTheme: ThemeData(
		colorScheme: ColorScheme.fromSeed(
		  seedColor: Colors.blue,
		  brightness: Brightness.dark,
		),
		textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
		useMaterial3: true,
	  ),
	  themeMode: themeProvider.themeMode,
	  home: const PortfolioHomePage(),
	);
  }
}


