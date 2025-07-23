import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/organisms/home/home_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

class HomeItemCardList extends StatefulWidget {
  final List<HomeItemCardModel> cardData;
  const HomeItemCardList({super.key, required this.cardData});

  @override
  State<HomeItemCardList> createState() => _HomeItemCardListState();
}

class _HomeItemCardListState extends State<HomeItemCardList> {
  List<HomeItemCard> cards = [];
  void initCards() {
    if (widget.cardData.isEmpty) return;
    for (var card in widget.cardData) {
      cards.add(
        HomeItemCard(
          imageProvider: card.imageProvider,
          date: card.date,
          category: card.category,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    initCards();
  }

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: 250,
          height: 250,
          child: CardSwiper(
            maxAngle: 30,
            allowedSwipeDirection: AllowedSwipeDirection.only(
              down: false,
              up: false,
              right: true,
              left: false,
            ),
            numberOfCardsDisplayed: 3,
            backCardOffset: Offset(-40, 0),
            padding: EdgeInsets.zero,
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
