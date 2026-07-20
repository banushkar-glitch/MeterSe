import 'package:flutter/material.dart';

class HeaderFooter extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget footer;
  final VoidCallback? onBack;

  const HeaderFooter({
    super.key,
    required this.title,
    required this.body,
    required this.footer,
    this.onBack,
  });



  @override
  Widget build(BuildContext context) {

    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

// Tablet/Desktop check
    final bool isTablet = width >= 600;
    final bool isDesktop = width >= 900;
    return Scaffold(

      backgroundColor: const Color(0xFFF5F5F5),

      bottomNavigationBar: SafeArea(
        top: false,
        child: footer,
      ),

      body: SafeArea(
        child: Column(

          children: [

            /// HEADER
            Container(
              height: isDesktop
                  ? 95
                  : isTablet
                  ? 85
                  : 75,
              width: double.infinity,
              color: const Color(0xFFFFD329),

              child: Row(

                children: [

                  IconButton(
                    iconSize: isDesktop
                        ? 38
                        : isTablet
                        ? 34
                        : 32,
                    splashRadius: 24,
                    padding: const EdgeInsets.all(12),
                    onPressed: onBack ?? () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style:  TextStyle(
                        fontSize: isDesktop
                            ? 30
                            : isTablet
                            ? 28
                            : 26,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),

                  SizedBox(
                    width: isDesktop
                        ? 60
                        : isTablet
                        ? 52
                        : 44,
                  ),

                ],
              ),
            ),

            /// BODY

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.06,
                  vertical: isDesktop
                      ? 30
                      : isTablet
                      ? 24
                      : 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: body,
                ),
              );
            },
  ),
  ),
          ],
        ),
      ),
    );
  }
}