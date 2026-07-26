import 'package:flutter/material.dart';
import 'package:hanzishu/data/componenttypinglist.dart';
import 'package:hanzishu/engine/inputzi.dart';
import 'package:hanzishu/ui/inputzipage.dart';
import 'package:hanzishu/utility.dart';

class Top500TypingSelectionPage extends StatefulWidget {
  const Top500TypingSelectionPage(/*{super.key}*/);

  @override
  State<Top500TypingSelectionPage> createState() =>
      _Top500TypingSelectionPageState();
}

class _Top500TypingSelectionPageState
    extends State<Top500TypingSelectionPage> {
  double? screenWidth;

  static const Color _deepText = Color(0xFF1F1B2D);
  static const Color _mutedText = Color(0xFF6F6284);
  static const Color _brandPurple = Color(0xFF6A35B8);
  static const Color _softPurple = Color(0xFFE5D7FA);
  static const Color _pageTop = Color(0xFFFBF7FF);
  static const Color _pageBottom = Color(0xFFFFFFFF);

  double getSizeRatioWithLimit() {
    return Utility.getSizeRatioWithLimit(screenWidth!);
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = Utility.getScreenWidth(context);

    return Scaffold(
      backgroundColor: _pageBottom,
      appBar: AppBar(
        title: Text(
          getString(706),
          style: const TextStyle(
            color: _deepText,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: _deepText,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_pageTop, _pageBottom],
          ),
        ),
        child: SingleChildScrollView(
          child: _buildContent(context),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final ratio = getSizeRatioWithLimit();

    return Stack(
      children: [
        Positioned(
          right: -62 * ratio,
          top: 18 * ratio,
          child: _buildSoftBlob(
            size: 160 * ratio,
            color: const Color(0xFFEFE3FF),
          ),
        ),
        Positioned(
          left: -58 * ratio,
          top: 118 * ratio,
          child: _buildSoftBlob(
            size: 138 * ratio,
            color: const Color(0xFFFFF0C9),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            28 * ratio,
            14 * ratio,
            28 * ratio,
            34 * ratio,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIntro(ratio),
              SizedBox(height: 12 * ratio),
              _buildGroupPanel(context, ratio),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIntro(double ratio) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 620;
        final text = Text(
          getString(707),
          textAlign: isNarrow ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: _deepText,
            fontSize: 15.5 * ratio,
            fontWeight: FontWeight.w700,
            height: 1.28,
          ),
        );
        final illustration = _buildIllustration(ratio);

        if (isNarrow) {
          return Column(
            children: [
              illustration,
              SizedBox(height: 8 * ratio),
              text,
            ],
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(vertical: 8 * ratio),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              illustration,
              SizedBox(width: 28 * ratio),
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 430 * ratio),
                  child: text,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIllustration(double ratio) {
    return SizedBox(
      width: 150 * ratio,
      height: 84 * ratio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 5 * ratio,
            top: 4 * ratio,
            child: Icon(
              Icons.auto_awesome,
              color: _brandPurple.withOpacity(0.40),
              size: 13 * ratio,
            ),
          ),
          _hanziTile('的', 16, const Color(0xFFE9DDFC), ratio),
          Positioned(
            left: 42 * ratio,
            child: _hanziTile('一', 8, const Color(0xFF7C4DFF), ratio,
                foreground: Colors.white),
          ),
          Positioned(
            right: 8 * ratio,
            bottom: 8 * ratio,
            child: _hanziTile('人', -7, const Color(0xFFFFE8B5), ratio,
                foreground: const Color(0xFF9A5B00)),
          ),
        ],
      ),
    );
  }

  Widget _hanziTile(
      String hanzi,
      double angleDegrees,
      Color background,
      double ratio, {
        Color foreground = _brandPurple,
      }) {
    return Transform.rotate(
      angle: angleDegrees * 3.141592653589793 / 180,
      child: Container(
        width: 56 * ratio,
        height: 56 * ratio,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12 * ratio),
          boxShadow: [
            BoxShadow(
              color: _brandPurple.withOpacity(0.12),
              blurRadius: 10 * ratio,
              offset: Offset(0, 5 * ratio),
            ),
          ],
        ),
        child: Center(
          child: Text(
            hanzi,
            style: TextStyle(
              color: foreground,
              fontSize: 33 * ratio,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupPanel(BuildContext context, double ratio) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        22 * ratio,
        20 * ratio,
        22 * ratio,
        22 * ratio,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(22 * ratio),
        border: Border.all(
          color: _softPurple.withOpacity(0.70),
          width: 1.2 * ratio,
        ),
        boxShadow: [
          BoxShadow(
            color: _brandPurple.withOpacity(0.07),
            blurRadius: 20 * ratio,
            offset: Offset(0, 9 * ratio),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPanelHeader(ratio),
          SizedBox(height: 18 * ratio),
          _buildGroupGrid(context, ratio),
        ],
      ),
    );
  }

  Widget _buildPanelHeader(double ratio) {
    return Row(
      children: [
        Container(
          width: 40 * ratio,
          height: 40 * ratio,
          decoration: BoxDecoration(
            color: Colors.indigo.withOpacity(0.10),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.format_list_numbered_rounded,
            color: Colors.indigo,
            size: 24 * ratio,
          ),
        ),
        SizedBox(width: 12 * ratio),
        Expanded(
          child: Text(
            getString(708),
            style: TextStyle(
              color: _mutedText,
              fontSize: 13.5 * ratio,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12 * ratio,
            vertical: 7 * ratio,
          ),
          decoration: BoxDecoration(
            color: _brandPurple.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12 * ratio),
          ),
          child: Text(
            getString(709),
            style: TextStyle(
              color: _brandPurple,
              fontSize: 12.5 * ratio,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupGrid(BuildContext context, double ratio) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns = 1;
        if (constraints.maxWidth >= 900) {
          columns = 3;
        } else if (constraints.maxWidth >= 560) {
          columns = 2;
        }

        final spacing = 14.0 * ratio;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(kTop500GroupCount, (groupId) {
            return SizedBox(
              width: cardWidth,
              child: _buildGroupCard(context, groupId, ratio),
            );
          }),
        );
      },
    );
  }

  Widget _buildGroupCard(
      BuildContext context, int groupId, double ratio) {
    final start = groupId * kTop500GroupSize + 1;
    final end = start + kTop500GroupSize - 1;
    final preview = getTop500Group(groupId).substring(0, 5);
    final color = Colors.primaries[(groupId * 2 + 3) % Colors.primaries.length];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14 * ratio),
        onTap: () => _startExercise(context, groupId),
        child: Container(
          padding: EdgeInsets.all(13 * ratio),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14 * ratio),
            border: Border.all(
              color: color.withOpacity(0.24),
              width: 1.1 * ratio,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.08),
                blurRadius: 11 * ratio,
                offset: Offset(0, 5 * ratio),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54 * ratio,
                height: 54 * ratio,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(16 * ratio),
                ),
                child: Center(
                  child: Text(
                    '${groupId + 1}',
                    style: TextStyle(
                      color: color,
                      fontSize: 25 * ratio,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 13 * ratio),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${getString(710)} ${groupId + 1}',
                      style: TextStyle(
                        color: _deepText,
                        fontSize: 14.8 * ratio,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4 * ratio),
                    Text(
                      '${getString(711)} $start–$end',
                      style: TextStyle(
                        color: _mutedText,
                        fontSize: 12.2 * ratio,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4 * ratio),
                    Text(
                      '$preview…',
                      style: TextStyle(
                        color: color,
                        fontSize: 16 * ratio,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2 * ratio,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: color,
                size: 24 * ratio,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoftBlob({required double size, required Color color}) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.55,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * 0.45),
          ),
        ),
      ),
    );
  }

  void _startExercise(BuildContext context, int groupId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InputZiPage(
          typingType: TypingType.Custom,
          lessonId: groupId,
          wordsStudy: getTop500Group(groupId),
          isSoundPrompt: false,
          inputMethod: InputMethod.Pinxin,
          showHint: HintType.Hint1,
          includeSkipSection: false,
          showSwitchMethod: false,
          pageTitle: getString(706),
          showCustomTypingAsSingleCharacter: false,
        ),
      ),
    );
  }
}
