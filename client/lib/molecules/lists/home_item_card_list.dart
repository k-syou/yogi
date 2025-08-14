import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/molecules/cards/home_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

class HomeItemCardList extends StatefulWidget {
  final List<HomeItemCardModel> cardData;
  final Function(int) onCardButtomPressed;
  const HomeItemCardList({
    super.key,
    required this.cardData,
    required this.onCardButtomPressed,
  });

  @override
  State<HomeItemCardList> createState() => _HomeItemCardListState();
}

class _HomeItemCardListState extends State<HomeItemCardList> {
  int currentIndex = 0;

  List<HomeItemCard> get cards {
    return widget.cardData
        .map(
          (card) => HomeItemCard(
            onTap: () => widget.onCardButtomPressed(card.id),
            imageProvider: card.imageProvider,
            date: card.date,
            category: card.category,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cardData.isEmpty) {
      return const SizedBox(
        height: 230,
        child: Center(
          child: Text('데이터를 불러오는 중...', style: TextStyle(color: Colors.grey)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(right: 0),
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: 300,
          height: 230,
          child: CardSwiper(
            scale: .85,
            maxAngle: 60,
            allowedSwipeDirection: AllowedSwipeDirection.only(
              down: false,
              up: false,
              right: true,
              left: true,
            ),
            numberOfCardsDisplayed: 3,
            backCardOffset: Offset(-30, 10),
            padding: EdgeInsets.zero,
            onSwipe: (previousIndex, currIndex, direction) {
              setState(() {
                currentIndex = currIndex ?? 0;
              });
              return true;
            },
            cardBuilder:
                (
                  context,
                  index,
                  horizontalOffsetPercentage,
                  verticalOffsetPercentage,
                ) {
                  return cards[index];
                },
            cardsCount: cards.length,
          ),
        ),
      ),
    );
  }
}
