import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';

class _FruitCardItem {
  final String id;
  final String assetPath;

  const _FruitCardItem({required this.id, required this.assetPath});
}

class PokerFruitCarousel extends StatefulWidget {
  const PokerFruitCarousel({super.key});

  @override
  State<PokerFruitCarousel> createState() => _PokerFruitCarouselState();
}

class _PokerFruitCarouselState extends State<PokerFruitCarousel> {
  static const List<_FruitCardItem> _cards = [
    _FruitCardItem(id: 'apel', assetPath: AppAssets.cardApple),
    _FruitCardItem(id: 'jeruk', assetPath: AppAssets.cardOrang),
    _FruitCardItem(id: 'pisang', assetPath: AppAssets.cardBanana),
  ];

  // Stores the card index sequence for the slots [Left, Middle, Right]
  List<int> _slotOrder = [0, 1, 2];

  // Sound player for card clicks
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
        AssetSource(AppAssets.bubblePop.replaceFirst('assets/', '')),
      );
    } catch (e) {
      debugPrint('Failed to play Bubble Pop: $e');
    }
  }

  void _onCardTap() {
    _playPop();
    setState(() {
      // The card on the right moves to the left, while the rest shift to the right
      _slotOrder = [_slotOrder[2], _slotOrder[0], _slotOrder[1]];
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final cardWidth = (constraints.maxWidth - (spacing * 2)) / 3;
        final cardHeight = cardWidth * 1.28;

        return SizedBox(
          width: constraints.maxWidth,
          height: cardHeight + 12,
          child: Stack(
            clipBehavior: Clip.none,
            children: List.generate(_cards.length, (cardIndex) {
              final slotPosition = _slotOrder.indexOf(cardIndex);
              final leftOffset = slotPosition * (cardWidth + spacing);

              // Smooth tilt & elevation effect, reminiscent of a fan of poker cards
              final double tiltAngle = switch (slotPosition) {
                0 => -0.03,
                2 => 0.03,
                _ => 0.0,
              };
              final double topOffset = slotPosition == 1 ? 0.0 : 5.0;

              return AnimatedPositioned(
                key: ValueKey(_cards[cardIndex].id),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeInOutCubic,
                left: leftOffset,
                top: topOffset,
                width: cardWidth,
                height: cardHeight,
                child: AnimatedRotation(
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeInOutCubic,
                  turns: tiltAngle / (2 * 3.1415926535),
                  child: GestureDetector(
                    onTap: _onCardTap,
                    child: Image.asset(
                      _cards[cardIndex].assetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
