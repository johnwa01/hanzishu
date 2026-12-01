import 'package:flutter/material.dart';
import 'package:hanzishu/data/characterdecompositionlist.dart';
import 'package:hanzishu/variables.dart';
import 'package:hanzishu/utility.dart';
import 'dart:ui';
import 'package:hanzishu/ui/shared/tutorialstepindicator.dart';
import 'package:hanzishu/ui/shared/tutorialcompletedialog.dart';
import 'package:hanzishu/ui/shared/hz_text_styles.dart';

/// Step 4: Hanzi Decomposition.
///
/// Page flow:
///   0. Landing page
///   1..N. One decomposition example at a time from theCharacterDecompositionList
///   Final. Completion dialog, then returns to ToolsPage so the controller can
///          continue to the next tutorial step.
class CharacterDecompositionPage extends StatefulWidget {
  const CharacterDecompositionPage({
    //super.key,
    this.onBack,
    this.onCompleted,
    this.onSkipStep,
  });

  final VoidCallback? onBack;
  final VoidCallback? onCompleted;
  final VoidCallback? onSkipStep;

  @override
  _CharacterDecompositionPageState createState() =>
      _CharacterDecompositionPageState();
}

class _CharacterDecompositionPageState extends State<CharacterDecompositionPage> {
  int currentIndex = 0; // 0 is landing page; examples start at 1.

  // Keep the landing entry (index 0), but omit the redundant final 好 example.
  int get totalExamples => theCharacterDecompositionList.length - 2;

  double _ratioForWidth(double width) {
    double ratio = width / 900.0;
    if (ratio > 1.15) ratio = 1.15;
    if (ratio < 0.78) ratio = 0.78;
    return ratio;
  }

  bool get _isLandingPage => currentIndex == 0;

  void _goBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.maybePop(context);
  }

  void _skipStep() {
    if (widget.onSkipStep != null) {
      widget.onSkipStep!();
      return;
    }

    // Same pattern as ComponentPage: tell ToolsPage this was not a true back
    // arrow exit, so it can continue to the next tutorial case.
    theIsBackArrowExit = false;
    Navigator.of(context).pop();
  }

  void _startStudy() {
    setState(() {
      currentIndex = 1;
    });
  }

  void _previous() {
    if (currentIndex <= 0) {
      _goBack();
      return;
    }

    setState(() {
      currentIndex--;
    });
  }

  void _continue() {
    if (_isLandingPage) {
      _startStudy();
      return;
    }

    if (currentIndex < totalExamples) {
      setState(() {
        currentIndex++;
      });
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => TutorialCompleteDialog(
        title: getString(640), //'Amazing!',
        badgeText: getString(641), //'Step 4 complete',
        message: getString(642), //'You have learned how to decompose Hanzi!',
        buttonText: getString(643), //'Start to practice typing Hanzi ->',
        mascotAsset: 'assets/core/mascot.png',
        onDone: () {
          Navigator.of(context).pop(); // dialog

          theIsBackArrowExit = false;
          Navigator.of(context).pop(); // InputZiPage
        },
      ),
    );
    //_showCompletedDialog();
  }

  void _finishStep() {
    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }

    theIsBackArrowExit = false;
    Navigator.of(context).pop();
  }

  void _showCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
          title: const Text(
            'Great Job!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26.0,
              fontWeight: FontWeight.w900,
              color: Color(0xFF102B4C),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const <Widget>[
              Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF2F80ED),
                size: 72.0,
              ),
              SizedBox(height: 16.0),
              Text(
                'You can now break characters into components.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17.0,
                  height: 1.35,
                  color: Color(0xFF405064),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F80ED),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28.0,
                  vertical: 14.0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18.0),
                ),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _finishStep();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0B1F3A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _goBack,
        ),
        centerTitle: true,
        title: Text(
          getString(627), //'Hanzi Decomposition',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0B1F3A),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F3FF), // lavender
              Color(0xFFF4FAFF), // soft blue
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isNarrow = constraints.maxWidth < 520;
              final double ratio = _ratioForWidth(constraints.maxWidth);
              //final double maxContentWidth = isNarrow ? constraints.maxWidth : 640.0;

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isNarrow ? 18.0 : 32.0,
                    vertical: 18.0,
                  ),
                  child: _isLandingPage
                      ? _buildLandingPage(isNarrow, ratio)
                      : _buildExamplePage(isNarrow, ratio),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLandingPage(bool isNarrow, double ratio) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Stack(
          alignment: Alignment.center,
          children: <Widget>[
            TutorialStepIndicator(
              currentStep: 4,
              ratio: ratio,
            ),

            Positioned(
              right: 0,
              child: TextButton(
                onPressed: _skipStep,
                child: Text(
                  getString(401), //'Skip Section',
                  style: TextStyle(
                    fontSize: isNarrow ? 13.0 : 15.0,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6C7686),
                  ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 16.0 * ratio),

        Text(
          getString(630), //'Top-left to Bottom-right',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: HzTextStyles.pageSubtitle.fontSize, //isNarrow ? 21.0 : 27.0,
            fontWeight: FontWeight.w900,
            color: Color(0xFF1677FF),
            height: 1.1,
          ),
        ),
        SizedBox(height: 12.0 * ratio),
        _DecompositionHero(isNarrow: isNarrow),
        SizedBox(height: 16.0 * ratio),
        _PrimaryButton(
          text: getString(631), //'Start Study',
          onPressed: _startStudy,
        ),
      ],
    );
  }

  Widget _buildExamplePage(bool isNarrow, double ratio) {
    final item = theCharacterDecompositionList[currentIndex];
    final List<String> components = _componentsForCharacter(item.character);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[

        Row(
          children: <Widget>[
            Expanded(
              child: _ExampleProgress(
                current: currentIndex,
                total: totalExamples,
                ratio: ratio,
              ),
            ),

            SizedBox(width: 12.0 * ratio),
            TextButton(
              onPressed: _skipStep,
              child: Text(
                getString(401), //'Skip Section',
                style: TextStyle(
                  fontSize: isNarrow ? 13.0 : 15.0,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6C7686),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 24.0 * ratio),

        Text(
          getString(item.nameStringId),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isNarrow ? 21.0 : 27.0,
            fontWeight: FontWeight.w900,
            color: Color(0xFF1677FF),
            height: 1.1,
          ),
        ),

        SizedBox(height: 22.0 * ratio),
        _CharacterExampleCard(
          character: item.character,
          components: components,
          ruleName: getString(item.nameStringId),
          isNarrow: isNarrow,
          ratio: ratio,
        ),
        SizedBox(height: 24.0 * ratio),
        _BottomNavigation(
          onPrevious: _previous,
          onContinue: _continue,
          isLast: currentIndex == totalExamples,
        ),
      ],
    );
  }

  List<String> _componentsForCharacter(String character) {
    switch (character) {
      case '明':
        return <String>['日', '月'];
      case '否':
        return <String>['不', '口'];
      case '问':
        return <String>['门', '口'];
      case '程':
        return <String>['禾', '口', '王'];
      case '想':
        return <String>['木', '目', '心'];
      case '好':
        return <String>['女', '子'];
      case '十':
        return <String>['十'];
      default:
        return <String>[character];
    }
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: List.generate(totalSteps * 2 - 1, (int index) {
          if (index.isOdd) {
            final int leftStep = (index + 1) ~/ 2;
            final bool isCompletedLine = leftStep < currentStep;
            return Container(
              width: 34.0,
              height: 2.5,
              decoration: BoxDecoration(
                color: isCompletedLine
                    ? const Color(0xFF2F80ED)
                    : const Color(0xFFD7E0EE),
                borderRadius: BorderRadius.circular(999.0),
              ),
            );
          }

          final int step = index ~/ 2 + 1;
          final bool isCurrent = step == currentStep;
          final bool isCompleted = step < currentStep;

          if (isCompleted) {
            return Container(
              width: 30.0,
              height: 30.0,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF2F80ED),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 19.0,
              ),
            );
          }

          return Container(
            width: isCurrent ? 38.0 : 30.0,
            height: isCurrent ? 38.0 : 30.0,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCurrent ? const Color(0xFF2F80ED) : Colors.white,
              border: Border.all(
                color: isCurrent
                    ? const Color(0xFFDCEBFF)
                    : const Color(0xFFD7E0EE),
                width: isCurrent ? 5.0 : 1.5,
              ),
              boxShadow: isCurrent
                  ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x221677FF),
                  blurRadius: 12.0,
                  offset: Offset(0, 4.0),
                ),
              ]
                  : null,
            ),
            child: Text(
              '$step',
              style: TextStyle(
                color: isCurrent ? Colors.white : const Color(0xFF8B98AA),
                fontSize: isCurrent ? 17.0 : 13.0,
                fontWeight: FontWeight.w900,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ExampleProgress extends StatelessWidget {
  const _ExampleProgress({
    required this.current,
    required this.total,
    required this.ratio,
  });

  final int current;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: LinearProgressIndicator(
            value: current / total,
            minHeight: 3.0,
            backgroundColor: const Color(0xFFD7E0EE),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2F80ED)),
          ),
        ),
        SizedBox(width: 10.0 * ratio),
        Text(
          '$current / $total',
          style: TextStyle(
            fontSize: 13.0 * ratio,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF7A8798),
          ),
        ),
      ],
    );
  }
}

class _DecompositionHero extends StatelessWidget {
  const _DecompositionHero({required this.isNarrow});

  final bool isNarrow;

  @override
  Widget build(BuildContext context) {
    final double width = isNarrow ? 350.0 : 450.0;
    final double height = isNarrow ? 410.0 : 460.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.0),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 24.0,
            offset: Offset(0, 10.0),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 450,
            height: 460,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                const Positioned.fill(child: _SoftGlow()),
                const Positioned(
                  left: 105, top: 25, width: 240, height: 170,
                  child: CustomPaint(painter: _DecompositionOrderPainter()),
                ),
                Positioned.fill(
                  child: CustomPaint(painter: _DottedPathPainter()),
                ),
                const Positioned(
                  left: 46, top: 220,
                  child: _ComponentBlock(label: '1', number: '1',
                      color: Color(0xFF58D84D), rotate: -0.06),
                ),
                const Positioned(
                  left: 180, top: 300,
                  child: _ComponentBlock(label: '2', number: '2',
                      color: Color(0xFFFFC928), rotate: 0.02),
                ),
                const Positioned(
                  right: 46, bottom: 28,
                  child: _ComponentBlock(label: '3', number: '3',
                      color: Color(0xFF2196F3), rotate: 0.05),
                ),
                const Positioned(left: 48, top: 155,
                    child: _Sparkle(color: Color(0xFFFFC928))),
                const Positioned(right: 48, top: 195,
                    child: _Sparkle(color: Color(0xFF28A8FF))),
                const Positioned(right: 60, top: 110,
                    child: _Sparkle(color: Color(0xFFFFC928), small: true)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterExampleCard extends StatelessWidget {
  const _CharacterExampleCard({
    required this.character,
    required this.components,
    required this.ruleName,
    required this.isNarrow,
    required this.ratio,
  });

  final String character;
  final List<String> components;
  final String ruleName;
  final bool isNarrow;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final double cardWidth = isNarrow ? 350.0 : 520.0;
    final double cardHeight = isNarrow ? 430.0 : 470.0;

    return Container(
      width: cardWidth,
      constraints: BoxConstraints(minHeight: cardHeight),
      padding: EdgeInsets.symmetric(
        horizontal: 22.0 * ratio,
        vertical: 24.0 * ratio,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.0 * ratio),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 24.0,
            offset: Offset(0, 10.0),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CustomPaint(
            foregroundPainter: _DecompositionGuidePainter(character),
            child: Text(
              character,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isNarrow ? 118.0 : 142.0,
                fontWeight: character == '问'
                    ? FontWeight.w700
                    : FontWeight.w900,
                color: const Color(0xFF102B4C),
                height: 1.0,
                shadows: const <Shadow>[
                  Shadow(
                    color: Color(0x22000000),
                    blurRadius: 5.0,
                    offset: Offset(2.0, 3.0),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.0 * ratio),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            color: const Color(0xFF8EA2B8),
            size: 42.0 * ratio,
          ),
          SizedBox(height: 12.0 * ratio),
          _ComponentLayout(
            character: character,
            components: components,
            ratio: ratio,
          ),
          if (ruleName == 'Components Only' || ruleName == 'Keep Crossed Strokes')
            Padding(
              padding: EdgeInsets.only(top: 18.0 * ratio),
              child: Text(
                ruleName == 'Components Only'
                    ? 'Break into components, not individual strokes.'
                    : 'Keep crossed strokes together.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.0 * ratio,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF6C7686),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Visual split guides for the large example character only.
class _DecompositionGuidePainter extends CustomPainter {
  const _DecompositionGuidePainter(this.character);

  final String character;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint guide = Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = 2.0 * size.shortestSide / 142.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Positions are relative to the character's text box, not the card.
    Offset point(double x, double y) =>
        Offset(size.width * x, size.height * y);

    void line(double x1, double y1, double x2, double y2) {
      canvas.drawLine(point(x1, y1), point(x2, y2), guide);
    }

    switch (character) {
      case '明':
        canvas.drawPath(
          Path()
            ..moveTo(point(0.46, 0.04).dx, point(0.46, 0.04).dy)
            ..lineTo(point(0.46, 0.70).dx, point(0.46, 0.70).dy)
            ..quadraticBezierTo(
              point(0.45, 0.83).dx, point(0.45, 0.83).dy,
              point(0.24, 1.02).dx, point(0.24, 1.02).dy,
            ),
          guide,
        );
        break;
      case '否':
        line(0.04, 0.615, 0.96, 0.615);
        break;
      case '问':
        canvas.drawOval(
          Rect.fromCenter(
            center: point(0.50, 0.61),
            width: size.width * 0.55,
            height: size.height * 0.56,
          ),
          guide,
        );
        break;
      case '程':
        canvas.drawPath(
          Path()
            ..moveTo(point(0.44, 0.04).dx, point(0.44, 0.04).dy)
            ..lineTo(point(0.44, 0.72).dx, point(0.44, 0.72).dy)
            ..quadraticBezierTo(
              point(0.43, 0.84).dx, point(0.43, 0.84).dy,
              point(0.33, 1.02).dx, point(0.33, 1.02).dy,
            ),
          guide,
        );
        line(0.44, 0.50, 0.96, 0.50);
        break;
      case '想':
        line(0.04, 0.69, 0.96, 0.69);
        line(0.485, 0.04, 0.485, 0.69);
        break;
      default:
      // Keep 十 (and any other example) unchanged.
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _DecompositionGuidePainter oldDelegate) =>
      oldDelegate.character != character;
}

class _ComponentLayout extends StatelessWidget {
  const _ComponentLayout({
    required this.character,
    required this.components,
    required this.ratio,
  });

  final String character;
  final List<String> components;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    if (character == '否') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _SmallComponentChip(label: components[0], number: 1, color: const Color(0xFF58D84D), ratio: ratio),
          SizedBox(height: 12.0 * ratio),
          _SmallComponentChip(label: components[1], number: 2, color: const Color(0xFFFFC928), ratio: ratio),
        ],
      );
    }

    if (character == '程') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _SmallComponentChip(label: components[0], number: 1, color: const Color(0xFF58D84D), ratio: ratio),
          SizedBox(height: 14.0 * ratio),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _SmallComponentChip(label: components[1], number: 2, color: const Color(0xFFFFC928), ratio: ratio),
              SizedBox(width: 14.0 * ratio),
              _SmallComponentChip(label: components[2], number: 3, color: const Color(0xFF2196F3), ratio: ratio),
            ],
          ),
        ],
      );
    }

    if (character == '想') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _SmallComponentChip(label: components[0], number: 1, color: const Color(0xFF58D84D), ratio: ratio),
              SizedBox(width: 14.0 * ratio),
              _SmallComponentChip(label: components[1], number: 2, color: const Color(0xFFFFC928), ratio: ratio),
            ],
          ),
          SizedBox(height: 14.0 * ratio),
          _SmallComponentChip(label: components[2], number: 3, color: const Color(0xFF2196F3), ratio: ratio),
        ],
      );
    }

    if (character == '十') {
      return _SmallComponentChip(
        label: components[0],
        number: 1,
        color: const Color(0xFF58D84D),
        ratio: ratio,
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14.0 * ratio,
      runSpacing: 14.0 * ratio,
      children: <Widget>[
        for (int i = 0; i < components.length; i++)
          _SmallComponentChip(
            label: components[i],
            number: i + 1,
            color: i == 0
                ? const Color(0xFF58D84D)
                : i == 1
                ? const Color(0xFFFFC928)
                : const Color(0xFF2196F3),
            ratio: ratio,
          ),
      ],
    );
  }
}

class _SmallComponentChip extends StatelessWidget {
  const _SmallComponentChip({
    required this.label,
    required this.number,
    required this.color,
    required this.ratio,
  });

  final String label;
  final int number;
  final Color color;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: 92.0 * ratio,
          height: 82.0 * ratio,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0 * ratio),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Colors.white.withOpacity(0.42), color],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: color.withOpacity(0.28),
                blurRadius: 15.0 * ratio,
                offset: Offset(0, 8.0 * ratio),
              ),
              const BoxShadow(
                color: Color(0x16000000),
                blurRadius: 7.0,
                offset: Offset(3.0, 5.0),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 42.0 * ratio,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF102B4C),
              shadows: const <Shadow>[
                Shadow(
                  color: Color(0x22000000),
                  blurRadius: 3.0,
                  offset: Offset(1.5, 2.0),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: -8.0 * ratio,
          top: -10.0 * ratio,
          child: Container(
            width: 32.0 * ratio,
            height: 32.0 * ratio,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: Colors.white.withOpacity(0.75), width: 2.0),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 6.0,
                  offset: Offset(0, 3.0),
                ),
              ],
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.0 * ratio,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ComponentBlock extends StatelessWidget {
  const _ComponentBlock({
    required this.label,
    required this.number,
    required this.color,
    this.rotate = 0,
  });

  final String label;
  final String number;
  final Color color;
  final double rotate;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotate,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: 100.0,
            height: 92.0,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(22.0),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: color.withOpacity(0.38),
                  blurRadius: 18.0,
                  offset: const Offset(0, 10.0),
                ),
                const BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 8.0,
                  offset: Offset(4.0, 6.0),
                ),
              ],
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Colors.white.withOpacity(0.35), color],
              ),
            ),
            child: Container(
              width: label == '1' ? 24.0 : 48.0,
              height: label == '1' ? 60.0 : label == '2' ? 42.0 : 18.0,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF102B4C), width: 3),
              ),
            ),
          ),
          Positioned(
            left: -10.0,
            top: -14.0,
            child: Container(
              width: 38.0,
              height: 38.0,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 8.0,
                    offset: Offset(0, 4.0),
                  ),
                ],
                border: Border.all(color: Colors.white.withOpacity(0.7), width: 2.0),
              ),
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Abstract component order: left, upper-right, lower-right.
class _DecompositionOrderPainter extends CustomPainter {
  const _DecompositionOrderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 240, size.height / 170);
    final fill = Paint();
    final outline = Paint()
      ..color = const Color(0xFF102B4C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;
    const left = Rect.fromLTRB(3, 3, 93, 167);
    const upper = Rect.fromLTRB(93, 3, 237, 118);
    const lower = Rect.fromLTRB(93, 118, 237, 167);
    canvas.drawRect(left, fill..color = const Color(0xFFC9F0BB));
    canvas.drawRect(upper, fill..color = const Color(0xFFFFE99A));
    canvas.drawRect(lower, fill..color = const Color(0xFFAADFF5));
    canvas.drawRect(const Rect.fromLTRB(3, 3, 237, 167), outline);
    canvas.drawLine(const Offset(93, 3), const Offset(93, 167), outline);
    canvas.drawLine(const Offset(93, 118), const Offset(237, 118), outline);

    void number(String value, Offset center, double fontSize) {
      final text = TextPainter(
        text: TextSpan(text: value, style: TextStyle(
            color: const Color(0xFF102B4C), fontSize: fontSize,
            fontWeight: FontWeight.w900)),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    }
    number('1', const Offset(43, 89), 42);
    number('2', const Offset(168, 57), 42);
    number('3', const Offset(183, 143), 34);

    final arrow = Path()
      ..moveTo(42, 37)
      ..cubicTo(92, 37, 89, 116, 141, 143);
    final head = Path()
      ..moveTo(124, 144)
      ..lineTo(141, 143)
      ..lineTo(132, 128);
    final arrowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white
      ..strokeWidth = 9;
    canvas.drawPath(arrow, arrowPaint);
    canvas.drawPath(head, arrowPaint);
    arrowPaint..color = const Color(0xFF6F35E8)..strokeWidth = 5;
    canvas.drawPath(arrow, arrowPaint);
    canvas.drawPath(head, arrowPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DecompositionOrderPainter oldDelegate) => false;
}

class _DottedPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = const Color(0xFF8EA2B8)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Path path = Path()
      ..moveTo(size.width * 0.31, size.height * 0.60)
      ..cubicTo(
        size.width * 0.46,
        size.height * 0.60,
        size.width * 0.42,
        size.height * 0.73,
        size.width * 0.55,
        size.height * 0.72,
      )
      ..cubicTo(
        size.width * 0.72,
        size.height * 0.72,
        size.width * 0.66,
        size.height * 0.86,
        size.width * 0.77,
        size.height * 0.86,
      );

    _drawDashedPath(canvas, path, paint, dashLength: 8.0, gapLength: 10.0);
  }

  void _drawDashedPath(
      Canvas canvas,
      Path path,
      Paint paint, {
        required double dashLength,
        required double gapLength,
      }) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double next = distance + dashLength;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SoftGlow extends StatelessWidget {
  const _SoftGlow();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.0),
        gradient: const RadialGradient(
          center: Alignment(0, -0.28),
          radius: 0.72,
          colors: <Color>[
            Color(0xFFFFF3C8),
            Color(0x00FFF3C8),
          ],
        ),
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.color, this.small = false});

  final Color color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final double size = small ? 18.0 : 26.0;
    return Icon(Icons.auto_awesome, size: size, color: color);
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420.0),
      child: SizedBox(
        width: double.infinity,
        height: 54.0,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6F35E8),
            foregroundColor: Colors.white,
            elevation: 8.0,
            shadowColor: const Color(0x556F35E8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22.0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                text,
                style: const TextStyle(
                  fontSize: 23.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 16.0),
              const Icon(Icons.arrow_forward_rounded, size: 29.0),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({
    required this.onPrevious,
    required this.onContinue,
    required this.isLast,
  });

  final VoidCallback onPrevious;
  final VoidCallback onContinue;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        TextButton(
          onPressed: onPrevious,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF6C7686),
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
          ),
          child: Text(
            getString(405), //'Previous',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 48.0),
        ElevatedButton(
          onPressed: onContinue,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1677FF),
            foregroundColor: Colors.white,
            elevation: 5.0,
            shadowColor: const Color(0x441677FF),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 13.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.0),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                isLast ? getString(639)/*'Finish'*/ : getString(285)/*'Continue'*/,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8.0),
              const Icon(Icons.arrow_forward_rounded, size: 21.0),
            ],
          ),
        ),
      ],
    );
  }
}
