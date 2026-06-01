import 'package:flutter/material.dart';
import '../models/racer_model.dart';
import '../services/audio_service.dart';

class RacerCard extends StatefulWidget {
  final RacerModel racer;
  final double currentBet;
  final double maxAllowedBet; // Remaining balance + current bet on this racer
  final ValueChanged<double> onBetChanged;

  const RacerCard({
    super.key,
    required this.racer,
    required this.currentBet,
    required this.maxAllowedBet,
    required this.onBetChanged,
  });

  @override
  State<RacerCard> createState() => _RacerCardState();
}

class _RacerCardState extends State<RacerCard> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.currentBet.toStringAsFixed(0),
    );
  }

  @override
  void didUpdateWidget(covariant RacerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentBet != widget.currentBet) {
      final textVal = widget.currentBet.toStringAsFixed(0);
      if (_textController.text != textVal) {
        _textController.text = textVal;
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _handleTextChange(String text) {
    if (text.isEmpty) {
      widget.onBetChanged(0.0);
      return;
    }
    final parsed = double.tryParse(text);
    if (parsed != null) {
      if (parsed > widget.maxAllowedBet) {
        widget.onBetChanged(widget.maxAllowedBet);
        // Force the text field to display the capped value immediately
        final textVal = widget.maxAllowedBet.toStringAsFixed(0);
        _textController.text = textVal;
        _textController.selection = TextSelection.fromPosition(
          TextPosition(offset: textVal.length),
        );
      } else if (parsed >= 0.0) {
        widget.onBetChanged(parsed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final potentialPayout = widget.currentBet * widget.racer.odds;
    final hasBet = widget.currentBet > 0;
    
    // Determine the slider's max value. Avoid division-by-zero or equal limits exceptions in Flutter Slider
    final double sliderMax = widget.maxAllowedBet > 0.0 ? widget.maxAllowedBet : 1.0;
    final bool isSliderEnabled = widget.maxAllowedBet > 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF6EC), // Warm Cream Stable Card
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasBet ? widget.racer.color : const Color(0xFF8D6E63), // Color glow or wood border
          width: hasBet ? 3.0 : 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: hasBet ? widget.racer.color.withOpacity(0.2) : Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header info: stable panel
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: widget.racer.color.withOpacity(0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: widget.racer.color, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: widget.racer.color.withOpacity(0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  widget.racer.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.racer.name.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF3E2F23), // Deep wood brown text
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.racer.rating.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF8D6E63), // Secondary wood brown
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${widget.racer.odds.toStringAsFixed(1)}x',
                    style: TextStyle(
                      color: widget.racer.color == const Color(0xFFECEFF1) ? Colors.blueGrey.shade700 : widget.racer.color,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'NHÂN THƯỞNG',
                    style: TextStyle(
                      color: Color(0xFF8D6E63),
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1. Slider Betting Row
          Row(
            children: [
              const Text(
                'KÉO CƯỢC:',
                style: TextStyle(
                  color: Color(0xFF8D6E63),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                  ),
                  child: Slider(
                    value: widget.currentBet.clamp(0.0, sliderMax),
                    min: 0.0,
                    max: sliderMax,
                    activeColor: widget.racer.color == const Color(0xFFECEFF1) ? const Color(0xFF8D6E63) : widget.racer.color,
                    inactiveColor: const Color(0xFFE6DED7),
                    onChanged: isSliderEnabled
                        ? (val) {
                            widget.onBetChanged(val.roundToDouble());
                          }
                        : null,
                  ),
                ),
              ),
              Text(
                'TỐI ĐA: \$${widget.maxAllowedBet.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Color(0xFF8D6E63),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          
          // 2. Direct Input & Quick Action Adjuster row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Direct Input TextField with +/- controls
              Row(
                children: [
                  _buildBetAdjustButton(
                    icon: Icons.remove,
                    onPressed: widget.currentBet > 0
                        ? () {
                            final newBet = (widget.currentBet - 10).clamp(0.0, widget.maxAllowedBet);
                            widget.onBetChanged(newBet);
                          }
                        : null,
                  ),
                  const SizedBox(width: 4),
                  // Direct Input TextField
                  SizedBox(
                    width: 76,
                    height: 34,
                    child: TextField(
                      controller: _textController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF3E2F23),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        prefixText: r'$',
                        prefixStyle: const TextStyle(
                          color: Color(0xFF8D6E63),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF8D6E63), width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: widget.racer.color, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.65),
                      ),
                      onChanged: _handleTextChange,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _buildBetAdjustButton(
                    icon: Icons.add,
                    onPressed: widget.maxAllowedBet >= 10
                        ? () {
                            final newBet = (widget.currentBet + 10).clamp(0.0, widget.maxAllowedBet);
                            widget.onBetChanged(newBet);
                          }
                        : null,
                  ),
                ],
              ),
              
              // Preset shortcuts
              Row(
                children: [
                  _buildPresetButton(
                    text: '+10',
                    onPressed: widget.maxAllowedBet >= 10
                        ? () {
                            final newBet = (widget.currentBet + 10).clamp(0.0, widget.maxAllowedBet);
                            widget.onBetChanged(newBet);
                          }
                        : null,
                  ),
                  const SizedBox(width: 4),
                  _buildPresetButton(
                    text: 'MAX',
                    onPressed: widget.maxAllowedBet > widget.currentBet
                        ? () {
                            widget.onBetChanged(widget.maxAllowedBet);
                          }
                        : null,
                  ),
                  const SizedBox(width: 4),
                  _buildPresetButton(
                    text: 'CLR',
                    onPressed: widget.currentBet > 0
                        ? () {
                            widget.onBetChanged(0.0);
                          }
                        : null,
                  ),
                ],
              ),
            ],
          ),
          
          // Potential win calculation
          if (hasBet) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: widget.racer.color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: widget.racer.color.withOpacity(0.2), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TIỀN THƯỞNG DỰ KIẾN:',
                    style: TextStyle(
                      color: Color(0xFF8D6E63),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$${potentialPayout.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: widget.racer.color == const Color(0xFFECEFF1) ? Colors.blueGrey.shade700 : widget.racer.color,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBetAdjustButton({required IconData icon, VoidCallback? onPressed}) {
    final isEnabled = onPressed != null;
    return Container(
      decoration: BoxDecoration(
        color: isEnabled ? const Color(0xFF8D6E63) : const Color(0xFFE6DED7), // Wooden block
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF5D4037), width: 1.5),
        boxShadow: isEnabled
            ? [
                const BoxShadow(
                  color: Color(0xFF4E342E), // Wooden shadow depth
                  offset: Offset(0, 3.5),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: isEnabled ? () {
            AudioService().playClick();
            onPressed();
          } : null,
          child: SizedBox(
            width: 34,
            height: 32,
            child: Icon(
              icon,
              color: isEnabled ? Colors.white : Colors.grey.shade400,
              size: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPresetButton({required String text, VoidCallback? onPressed}) {
    final isEnabled = onPressed != null;
    return Container(
      decoration: BoxDecoration(
        color: isEnabled ? const Color(0xFF8D6E63) : const Color(0xFFE6DED7), // Wooden block
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF5D4037), width: 1.2),
        boxShadow: isEnabled
            ? [
                const BoxShadow(
                  color: Color(0xFF4E342E),
                  offset: Offset(0, 2.5),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: isEnabled ? () {
            AudioService().playClick();
            onPressed();
          } : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              text,
              style: TextStyle(
                color: isEnabled ? Colors.white : Colors.grey.shade400,
                fontSize: 9,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
