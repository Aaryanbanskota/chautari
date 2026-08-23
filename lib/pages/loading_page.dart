import 'package:flutter/material.dart';

import '../components/chautari_logo.dart';
import '../routes/app_routes.dart';
import '../styles/loading_page_style.dart';

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChautariLogo(size: 112),
              SizedBox(height: 24),
              Text('Chautari', style: LoadingPageStyle.title),
              SizedBox(height: 8),
              Text(
                'Your community, together.',
                style: LoadingPageStyle.subtitle,
              ),
              SizedBox(height: 34),
              SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
