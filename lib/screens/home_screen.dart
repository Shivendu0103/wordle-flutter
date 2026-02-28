import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import 'game_board_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyState = ref.watch(dailyGameProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF121413), // Deep dark background
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   // Avatar
                   Container(
                     decoration: BoxDecoration(
                       shape: BoxShape.circle,
                       border: Border.all(color: const Color(0xFF25F478), width: 2),
                     ),
                     child: CircleAvatar(
                       radius: 20,
                       backgroundColor: Colors.white24,
                       child: Icon(Icons.person, color: Colors.white70),
                     ),
                   ),
                   // Stats Pill
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                     decoration: BoxDecoration(
                       color: const Color(0xFF1E211E),
                       borderRadius: BorderRadius.circular(20),
                     ),
                     child: Row(
                       children: [
                         const Icon(Icons.local_fire_department, color: Colors.deepOrange, size: 18),
                         const SizedBox(width: 4),
                         Text('${dailyState.streak}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                         const SizedBox(width: 12),
                         Container(width: 1, height: 16, color: Colors.white24),
                         const SizedBox(width: 12),
                         const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                         const SizedBox(width: 4),
                         Text('${dailyState.coins}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                       ],
                     ),
                   ),
                   // Settings Gear
                   Container(
                     padding: const EdgeInsets.all(8),
                     decoration: const BoxDecoration(
                       color: Color(0xFF1E211E),
                       shape: BoxShape.circle,
                     ),
                     child: const Icon(Icons.settings, color: Colors.white70, size: 24),
                   ),
                ],
              ),
              const SizedBox(height: 24),

              // Daily Wordle Hero Card
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF172D1E), // Dark green background
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF2A4232), width: 1),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF25F478).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "DAILY WORDLE",
                            style: TextStyle(
                              color: Color(0xFF25F478),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        Row(
                          children: const [
                            Icon(Icons.access_time, color: Colors.white54, size: 14),
                            SizedBox(width: 4),
                            Text("14h 32m left", style: TextStyle(color: Colors.white54, fontSize: 12)),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Title
                    const Text(
                      "Today's\nWordle",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Subtitle
                    const Text(
                      "Find the hidden 5-letter word in 6\ntries to keep your streak alive.",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Bottom Row: Avatars & Play Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Avatars (Placeholder rendering overlapping)
                        Row(
                          children: [
                            const CircleAvatar(radius: 14, backgroundColor: Colors.white24, child: Icon(Icons.person, size: 16)),
                            Transform.translate(offset: const Offset(-8, 0), child: const CircleAvatar(radius: 14, backgroundColor: Colors.white24, child: Icon(Icons.person_3, size: 16))),
                            Transform.translate(offset: const Offset(-16, 0), child: const CircleAvatar(radius: 14, backgroundColor: Color(0xFF2A4232), child: Text("+42", style: TextStyle(fontSize: 10, color: Colors.white)))),
                          ],
                        ),
                        // Play Now Button
                        GestureDetector(
                          onTap: () {
                             Navigator.push(context, MaterialPageRoute(builder: (_) => const GameBoardScreen(mode: GameMode.daily)));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF25F478),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF25F478).withValues(alpha: 0.4),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.grid_view_rounded, color: Colors.black, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  "Play Now",
                                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Classic Wordle Row
              _buildWideModeCard(
                context,
                title: "Classic Wordle",
                subtitle: "Unlimited Practice & Levels",
                iconText: "A",
                iconColor: const Color(0xFF4A89E8), // Blue Icon
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const GameBoardScreen(mode: GameMode.classic)));
                }
              ),
              const SizedBox(height: 12),
              
              // Wordle Duel Row
              _buildWideModeCard(
                context,
                title: "Wordle Duel",
                subtitle: "Ranked PvP Battles",
                icon: Icons.sports_kabaddi,
                iconColor: const Color(0xFFE84A89), // Pink Icon
                onTap: () {
                   _showDuelOptionsModal(context);
                }
              ),

              const SizedBox(height: 24),

              // Micro Modes List (Scrollable Row)
              SizedBox(
                height: 140,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildSquareCard(
                      context, 
                      title: "4-Letter", 
                      subtitle: "Quick mode", 
                      icon: Icons.window_rounded,
                      iconBg: const Color(0xFF5D4088), // Purple
                      onTap: () {
                         Navigator.push(context, MaterialPageRoute(builder: (_) => const GameBoardScreen(mode: GameMode.classic, wordLength: 4)));
                      }
                    ),
                    const SizedBox(width: 12),
                    _buildSquareCard(
                      context, 
                      title: "Speed Wordle", 
                      subtitle: "Beat the clock", 
                      icon: Icons.electric_bolt_rounded,
                      iconBg: const Color(0xFF885724), // Orange/Brown 
                      onTap: () {}
                    ),
                    const SizedBox(width: 12),
                    _buildSquareCard(
                      context, 
                      title: "6-Letter", 
                      subtitle: "Expert mode", 
                      icon: Icons.psychology,
                      iconBg: const Color(0xFF246D66), // Teal
                      onTap: () {
                         Navigator.push(context, MaterialPageRoute(builder: (_) => const GameBoardScreen(mode: GameMode.classic, wordLength: 6)));
                      }
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Notification Pill Bottom
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E211E),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(radius: 12, backgroundColor: Colors.white24, child: Icon(Icons.person, size: 14)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                          children: [
                            TextSpan(text: "Alex M. ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                            TextSpan(text: "guessed the "),
                            TextSpan(text: "Daily Wordle ", style: TextStyle(color: Color(0xFF25F478))),
                            TextSpan(text: "in 3 tries!"),
                          ]
                        ),
                      ),
                    ),
                    const Icon(Icons.rss_feed, color: Colors.white38, size: 16),
                  ],
                ),
              ),

              const SizedBox(height: 80), // Padding for Bottom Navbar overlap
            ],
          ),
        ),
      ),
      extendBody: true, // Let body extend behind bottom nav
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // Helper Widget for Wide Cards
  Widget _buildWideModeCard(BuildContext context, {required String title, required String subtitle, String? iconText, IconData? icon, required Color iconColor, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E211E),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
               width: 48,
               height: 48,
               decoration: BoxDecoration(
                 color: iconColor.withValues(alpha: 0.2),
                 borderRadius: BorderRadius.circular(12),
               ),
               alignment: Alignment.center,
               child: iconText != null 
                  ? Text(iconText, style: TextStyle(color: iconColor, fontSize: 24, fontWeight: FontWeight.bold))
                  : Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white10,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chevron_right, color: Colors.white54, size: 20),
            )
          ],
        ),
      ),
    );
  }

  // Helper Widget for Square Items
  Widget _buildSquareCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color iconBg, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130, // Fixed width
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E211E),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
               padding: const EdgeInsets.all(10),
               decoration: BoxDecoration(
                 color: iconBg,
                 shape: BoxShape.circle,
               ),
               child: Icon(icon, color: Colors.white, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              ],
            )
          ],
        ),
      ),
    );
  }

  // Helper Widget for Bottom Nav Bar with FAB
  Widget _buildBottomNav() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: Container(
        color: const Color(0xFF121413).withValues(alpha: 0.95), // Semi-transparent
        height: 80,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Icons row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_filled, "Home", true),
                _buildNavItem(Icons.storefront, "Shop", false),
                const SizedBox(width: 48), // Center gap for Play button
                _buildNavItem(Icons.emoji_events, "Rank", false),
                _buildNavItem(Icons.person, "Profile", false),
              ],
            ),
            // Floating Center Button
            Positioned(
              bottom: 16, // Lifted up
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF25F478),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF25F478).withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 36),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: isActive ? const Color(0xFF25F478) : Colors.white54, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF25F478) : Colors.white54,
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  void _showDuelOptionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E211E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Wordle Duel",
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.shuffle),
              label: const Text("Find Random Match"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25F478),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const GameBoardScreen(mode: GameMode.duel, intent: 'random')));
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Create a Match"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE84A89),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const GameBoardScreen(mode: GameMode.duel, intent: 'create')));
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.group_add),
              label: const Text("Join with Code"),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white54, width: 2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
              onPressed: () {
                Navigator.pop(context);
                _showJoinMatchDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showJoinMatchDialog(BuildContext context) {
    String code = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E211E),
        title: const Text("Join Match", style: TextStyle(color: Colors.white)),
        content: TextField(
          style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          maxLength: 5,
          decoration: const InputDecoration(
            hintText: "CODE",
            hintStyle: TextStyle(color: Colors.white24),
            counterText: "",
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF25F478))),
          ),
          onChanged: (val) => code = val.toUpperCase(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25F478), foregroundColor: Colors.black),
            onPressed: () {
              if (code.length == 5) {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => GameBoardScreen(mode: GameMode.duel, intent: 'join', roomCode: code)));
              }
            },
            child: const Text("Join"),
          )
        ],
      )
    );
  }
}
