import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _player.setPlayerMode(PlayerMode.lowLatency);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playPop() async {
    try {
      await _player.stop();
      await _player.play(
        AssetSource(AppAssets.bubblePop06.replaceFirst('assets/', '')),
      );
    } catch (e) {
      debugPrint('Failed to play Bubble Pop 06: $e');
    }
  }

  void _handleTap(int index) {
    if (index != widget.currentIndex) _playPop();
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: AppAssets.icHome, label: 'Beranda'),
      (icon: AppAssets.icHistory, label: 'Riwayat'),
      (icon: AppAssets.icSetting, label: 'Pengaturan'),
    ];

    final navShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
    );

    // Navigasi 3 tombol punya inset bawah besar (~48dp), sedangkan
    // navigasi gesture hanya ~0-24dp. Padding bawah disesuaikan agar seimbang.
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final hasSystemButtons = bottomInset > 24;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          top: 14, // jarak ke konten di atas bar
          bottom: hasSystemButtons ? 8 : 14,
        ),
        child: Center(
          heightFactor: 1,
          child: SizedBox(
            width: 280,
            height: 70,
            child: Material(
              color: Colors.white,
              shape: navShape,
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final isSelected = widget.currentIndex == index;

                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _handleTap(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        color: isSelected
                            ? const Color(0xFFD6F5E3)
                            : Colors.transparent,
                        child: _BounceItem(
                          icon: item.icon,
                          label: item.label,
                          isSelected: isSelected,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BounceItem extends StatefulWidget {
  final String icon;
  final String label;
  final bool isSelected;

  const _BounceItem({
    required this.icon,
    required this.label,
    required this.isSelected,
  });

  @override
  State<_BounceItem> createState() => _BounceItemState();
}

class _BounceItemState extends State<_BounceItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _lift;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.25)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.25, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 75,
      ),
    ]).animate(_controller);

    _lift = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -6.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -6.0, end: 0.0)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 75,
      ),
    ]).animate(_controller);

    if (widget.isSelected) _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant _BounceItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _lift.value),
          child: Transform.scale(scale: _scale.value, child: child),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(widget.icon, width: 37, height: 37, fit: BoxFit.contain),
          const SizedBox(height: 3),
          Text(
            widget.label,
            style: GoogleFonts.poppins(
              fontSize: 7,
              fontWeight: widget.isSelected ? FontWeight.w700 : FontWeight.w500,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }
}