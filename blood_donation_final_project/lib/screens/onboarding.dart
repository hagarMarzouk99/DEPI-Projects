import 'package:drop1/core/app_color.dart';
import 'package:drop1/services/prefs_service.dart';
import 'package:drop1/widgets/custom_button.dart';
import 'package:flutter/material.dart';
 
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
 
  final List<Map<String, dynamic>> _pages = [
    {
      'icon': Icons.person_search,
      'title': 'Find compatible donors nearby',
      'desc':
          'Search verified blood donors in your area by blood type, distance, and real-time availability.',
    },
    {
      'icon': Icons.bloodtype,
      'title': 'Request blood in seconds',
      'desc':
          'Create an urgent blood request and alert nearby compatible donors instantly.',
    },
    {
      'icon': Icons.chat_bubble_outline,
      'title': 'Connect and save lives',
      'desc':
          'Chat directly with donors, coordinate the donation, and make a real difference.',
    },
  ];

  Future<void> _finish() async {
    await PrefsService().setSeenOnboarding();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _next() {
    if (_currentPage == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
            
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.water_drop,
                        color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'LifeDrop',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _finish,
                    child: const Text(
                      'Skip',
                      style: TextStyle(color: AppColors.textGrey, fontSize: 13),
                    ),
                  ),
                ],
              ),

             
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        
                        Container(
                          width: 170,
                          height: 170,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFE3E3),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 105,
                              height: 105,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                page['icon'],
                                color: AppColors.primary,
                                size: 48,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          page['title'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page['desc'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

         
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primary
                          : const Color(0xFFF1C9C9),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: isLast ? 'Get Started' : 'Next',
                showArrow: true,
                onPressed: _next,
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                  ),
                  GestureDetector(
                    onTap: _finish,
                    child: const Text(
                      'Sign in',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
