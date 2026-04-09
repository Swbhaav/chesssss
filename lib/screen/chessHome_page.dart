import 'package:flutter/material.dart';
import 'package:game_chess/screen/playWithAI.dart';
import 'package:game_chess/screen/playWithComputer.dart';

import '../component/custom_Card.dart';
import 'game_board.dart';

class ChessHomePage extends StatelessWidget {
  const ChessHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chess Game'), elevation: 0),
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.only(top: 20, left: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8),
                  Text(
                    'Choose your game mode and start playing',
                    style: TextStyle(color: Colors.grey[700], fontSize: 18),
                  ),
                ],
              ),
            ),

            SizedBox(height: 40),

            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Play with Player
                    VideoOptionCard(
                      icon: Icons.people,
                      title: 'Play with Player',
                      subtitle: 'Local multiplayer chess game',
                      color: Colors.green,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => GameBoard()),
                        );
                      },
                    ),

                    SizedBox(height: 20),

                    // Play with AI
                    VideoOptionCard(
                      icon: Icons.smart_toy,
                      title: 'Play with AI',
                      subtitle: 'Challenge advanced chess AI',
                      color: Colors.blue,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PlayWithAI()),
                        );
                      },
                    ),

                    SizedBox(height: 20),

                    // Play with Computer
                    VideoOptionCard(
                      icon: Icons.computer,
                      title: 'Play with Computer',
                      subtitle: 'Classic computer opponent',
                      color: Colors.purple,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlayWithComputer(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // // Bottom info card
            // Container(
            //   margin: EdgeInsets.only(bottom: 20),
            //   padding: EdgeInsets.all(16),
            //   decoration: BoxDecoration(
            //     color: Colors.amber[50],
            //     borderRadius: BorderRadius.circular(12),
            //     border: Border.all(color: Colors.amber[200]!),
            //   ),
            //   child: Row(
            //     children: [
            //       Icon(
            //         Icons.videogame_asset_sharp,
            //         color: Colors.amber[800],
            //         size: 24,
            //       ),
            //       SizedBox(width: 12),
            //       Expanded(
            //         child: Text(
            //           'Select a game mode to begin your chess adventure',
            //           style: TextStyle(
            //             color: Colors.amber[800],
            //             fontWeight: FontWeight.w500,
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
