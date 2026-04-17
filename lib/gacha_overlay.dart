import 'dart:math';

import 'package:flutter/material.dart';

import 'avatar_data.dart';

class GachaOverlay extends StatefulWidget {
  final Function(String, String) onResult; // 뽑힌 등급과 이미지 이름 전달
  final VoidCallback onClose; // 닫기 기능 전달

  const GachaOverlay({
    super.key,
    required this.onResult,
    required this.onClose,
  });

  @override
  State<GachaOverlay> createState() => _GachaOverlayState();
}

class _GachaOverlayState extends State<GachaOverlay>
    with TickerProviderStateMixin {
  late AnimationController _flipController; // 카드 뒤집기 애니메이션
  late AnimationController _shakeController; // 카드 흔들기 애니메이션

  bool isSpinning = false; // 가챠가 돌아가는 중인지
  bool isRevealed = false; // 아바타가 공개됐는지
  String? resultGrade; // 뽑힌 등급 (S+, A, B 등)
  String? resultImage; // 뽑힌 이미지 파일 이름
  Color cardColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    // 애니메이션 컨트롤러 초기화
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
  }

  // 🎰 가챠 시작! (등급 먼저 결정)
  void _startGacha() {
    setState(() {
      isSpinning = true;
      isRevealed = false;
    });

    // 1. 등급 결정 (S+: 5%, A: 25%, B: 70%)
    int random = Random().nextInt(100);
    String grade;
    if (random < 5)
      grade = "S+";
    else if (random < 30)
      grade = "A";
    else
      grade = "B";

    // 2. allAvatars 목록에서 해당 등급인 애들만 필터링!
    // (allAvatars가 다른 파일에 있다면 import 잊지 마!)
    List<AvatarInfo> filtered = allAvatars
        .where((a) => a.grade == grade)
        .toList();

    // 만약 해당 등급에 아바타가 하나도 없으면? (방어 코드)
    if (filtered.isEmpty) {
      filtered = [allAvatars[0]]; // 임시로 첫 번째 애라도 나오게!
    }

    // 3. 필터링된 애들 중 무작위 한 명 결정!
    AvatarInfo picked = filtered[Random().nextInt(filtered.length)];

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        resultGrade = picked.grade;
        // imagePath가 'assets/친구.png'라면 '친구'만 추출하는 로직
        resultImage = picked.imagePath.split('/').last.split('.').first;

        // 등급별 카드 색상
        if (resultGrade == "S+")
          cardColor = Colors.amber;
        else if (resultGrade == "A")
          cardColor = Colors.purpleAccent;
        else
          cardColor = Colors.blueGrey;
      });
      _flipController.forward(from: 0);
    });
  }

  // 🔥 등급 확인 후 터치하면 흔들리다가 팡! 아바타 공개
  void _revealAvatar() async {
    if (isRevealed || !isSpinning || resultGrade == null) return;

    // 1. 흔들기 시작 (repeat으로 짤랑짤랑)
    _shakeController.repeat(reverse: true);
    await Future.delayed(const Duration(milliseconds: 800)); // 0.8초간 흔들기
    _shakeController.stop();

    // 2. 아바타 공개 상태로 변경
    setState(() {
      isRevealed = true;
    });

    // 부모 위젯(main.dart)에 결과 알려주기
    widget.onResult(resultGrade!, resultImage!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 클릭 이벤트가 잘 전달되게 Scaffold로 감쌈
      backgroundColor: Colors.black.withOpacity(0.9),
      body: Stack(
        children: [
          // ❌ 상단 우측 닫기 버튼
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 40),
              onPressed: widget.onClose, // 메인에서 넘겨준 닫기 함수 실행!
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🃏 가챠 카드 영역
                if (isSpinning && resultGrade != null)
                  GestureDetector(
                    onTap: _revealAvatar, // 👈 카드 터치 이벤트!
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _flipController,
                        _shakeController,
                      ]),
                      builder: (context, child) {
                        // 흔들기 계산 (sin 함수로 좌우 이동)
                        double shake =
                            sin(_shakeController.value * pi * 10) * 8;

                        return Transform(
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(_flipController.value * pi)
                            ..translate(shake, 0.0), // 흔들림 적용
                          alignment: Alignment.center,
                          child: _flipController.value < 0.5
                              ? _buildCardBack() // 뒤집기 전 (뒷면)
                              : _buildCardFront(), // 뒤집은 후 (앞면)
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 50),

                // 🔘 가챠 돌리기 버튼
                if (!isSpinning)
                  ElevatedButton(
                    onPressed: _startGacha,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellowAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                    ),
                    child: const Text(
                      "가챠 돌리기!",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                // ✨ 결과 메시지
                if (isRevealed)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Text(
                      "🎉 아바타를 발견했다! 🎉",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🎴 카드 뒷면 (물음표 모양)
  Widget _buildCardBack() {
    return Container(
      width: 220,
      height: 320,
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 4),
      ),
      child: const Icon(Icons.help_outline, size: 100, color: Colors.white),
    );
  }

  // 🎴 카드 앞면 (등급 or 아바타 이미지)
  Widget _buildCardFront() {
    return Transform(
      transform: Matrix4.identity()..rotateY(pi), // 거울 반전 보정
      alignment: Alignment.center,
      child: Container(
        width: 220,
        height: 320,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(color: cardColor.withOpacity(0.6), blurRadius: 20),
          ],
        ),
        child: isRevealed
            ? Column(
                // 🌟 [아바타 공개 상태]
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/$resultImage.png',
                      width: 160,
                      height: 160,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    resultImage!,
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "등급: $resultGrade",
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              )
            : Center(
                // 🌟 [등급만 먼저 보여주는 상태]
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      resultGrade!,
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      "TOUCH ME!",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    _shakeController.dispose();
    super.dispose();
  }
}
