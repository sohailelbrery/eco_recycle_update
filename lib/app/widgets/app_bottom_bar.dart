import 'package:flutter/material.dart';

class AppBottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const AppBottomBar({
    super.key,
    required this.index,
    required this.onTap,
  });

  static double barHeight(BuildContext context) {
    return 104 + MediaQuery.of(context).padding.bottom;
  }

  @override
  Widget build(BuildContext context) {
    final safeB = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      width: double.infinity,
      height: 104 + safeB,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Transform.scale(
              scale: 1.08,
              child: Image.asset(
                'assets/images/bottom_cover.png',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: safeB + 10,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _ImgBtn(
                    asset: 'assets/images/nav_data.png',
                    selected: index == 0,
                    onTap: () => onTap(0),
                  ),
                  _ImgBtn(
                    asset: 'assets/images/nav_services.png',
                    selected: index == 1,
                    onTap: () => onTap(1),
                  ),
                  _ImgBtn(
                    asset: 'assets/images/nav_total_waste.png',
                    selected: index == 2,
                    onTap: () => onTap(2),
                  ),
                  _ImgBtn(
                    asset: 'assets/images/nav_shopping.png',
                    selected: index == 3,
                    onTap: () => onTap(3),
                  ),
                  _ImgBtn(
                    asset: 'assets/images/nav_settings.png',
                    selected: index == 4,
                    onTap: () => onTap(4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImgBtn extends StatelessWidget {
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  const _ImgBtn({
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, selected ? -8 : 0, 0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: selected
                    ? const [
                  BoxShadow(
                    color: Color(0x80FFFFFF),
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: Offset(0, 2),
                  ),
                ]
                    : const [],
              ),
              child: Opacity(
                opacity: selected ? 1.0 : 0.45,
                child: Image.asset(
                  asset,
                  height: selected ? 52 : 46,
                  width: selected ? 52 : 46,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
