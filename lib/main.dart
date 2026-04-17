import 'dart:async';
import 'dart:convert'; // 👈 🌟 [이거 추가!]
import 'dart:math'; // 👈 이거 꼭 추가!

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // 이걸 추가해야 해!
import 'package:supabase_flutter/supabase_flutter.dart';

import 'collection_screen.dart';
import 'gacha_overlay.dart';
import 'login_screen.dart';

void main() async {
  await dotenv.load(fileName: ".env");
  WidgetsFlutterBinding.ensureInitialized(); // 플러터 엔진 초기화 준비

  // 🔌 Supabase 연결! (가현이 대시보드 Project Settings -> API에서 복붙해 줘!)
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  runApp(const FriendFinderApp());
}

class FriendFinderApp extends StatelessWidget {
  const FriendFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}

// 🌟 머리 부분: PlazaScreen 클래스 (이걸 빼먹었었어! ㅠㅠ)
class PlazaScreen extends StatefulWidget {
  const PlazaScreen({super.key});

  @override
  State<PlazaScreen> createState() => _PlazaScreenState();
}

// 🌟 몸통 부분: 진짜 기능이 돌아가는 곳
class _PlazaScreenState extends State<PlazaScreen> {
  String myId = '로딩중...';
  String myNickname = '이름없음'; // 🌟 닉네임 변수 추가!
  int myCoin = 0; // 🌟 내 재화 변수 추가!
  String avatarName = '모래기호';
  bool showGacha = false; // 가챠 창 띄울지 말지!

  String statusMsg = '상태 메시지 없음 🫠';

  double posX = 100.0;
  double posY = 100.0;
  double speedX = 3.0;
  double speedY = 4.0;
  final double avatarSize = 150.0;
  Timer? _timer;
  // 🌟 Phase 4: 채팅용 변수 추가
  String myChatMsg = '';
  Timer? _chatTimer;
  // 🌟 Phase 4-2: 감정표현용 변수
  double myRotation = 0.0; // 내 회전 각도
  bool isSpinning = false; // 지금 도는 중인가?
  String myUuid = '';
  // String myLastGiftDate = ''; // ❌ 이건 지우고!
  Map<String, dynamic> myGiftHistory = {}; // ⭕ 🌟 여러 명을 기억할 '장부'로 변경!
  Map<String, dynamic> myQuestStatus = {};

  Map<String, dynamic> otherUsers = {}; // 다른 유저들 정보를 담을 바구니
  RealtimeChannel? _room; // 우리의 무전기 채널!
  int frameCount = 0; // 전송 속도 조절용 카운터

  // 🌟 1. 앱 켜질 때 제일 먼저 실행되는 곳! (딱 1개만 있어야 함)
  @override
  void initState() {
    super.initState();

    // 🌟 [여기 추가!] 태어날 때마다 위치랑 방향을 완전 랜덤으로 섞어버리기!
    final random = Random();
    posX = 50.0 + random.nextInt(150); // 시작 X 좌표 랜덤 (50 ~ 200 사이)
    posY = 50.0 + random.nextInt(200); // 시작 Y 좌표 랜덤 (50 ~ 250 사이)

    // 속도도 2.0 ~ 5.0 사이로 랜덤하게! 처음 튀는 방향(+, -)도 동전 던지기로 랜덤!
    speedX = (random.nextDouble() * 3 + 2) * (random.nextBool() ? 1 : -1);
    speedY = (random.nextDouble() * 3 + 2) * (random.nextBool() ? 1 : -1);

    _loadProfile();
    _setupMultiplayer();

    _timer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      _updatePosition();
    });
  }

  // 👇 🌟 Phase 3: 무전기 세팅 함수!
  void _setupMultiplayer() {
    _room = Supabase.instance.client.channel('plaza');

    _room!
        // 🚂 1번 칸: 위치 무전기
        .onBroadcast(
          event: 'move',
          callback: (payload) {
            final senderId = payload['id'];
            if (senderId == myId || senderId == '로딩중...') return;

            setState(() {
              payload['last_seen'] = DateTime.now().millisecondsSinceEpoch;
              otherUsers[senderId] = payload;
            });
          },
        )
        // 🚂 2번 칸: 선물 도착 무전기!
        .onBroadcast(
          event: 'gift_received',
          callback: (payload) {
            final targetUuid = payload['target_uuid'];
            final senderNickname = payload['sender_nickname'];
            final addedCoin =
                payload['added_coin'] ?? 30; // 👈 🌟 무전기에 담긴 코인 양 꺼내기

            // 나한테 온 선물이 맞으면?
            if (targetUuid == myUuid) {
              // 👇 🌟 [핵심 4] 화면 상단의 내 코인을 즉시 +30 업데이트!! (완벽한 실시간✨)
              setState(() {
                myCoin += addedCoin as int;
              });

              // 핑크색 알림 뙇!!
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('🎁 $senderNickname님이 30🪙 선물 도착!'),
                  backgroundColor: Colors.pinkAccent,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          },
        )
        // 🚂 마지막 칸: 구독 시작!
        .subscribe();
  }

  // 🌟 2. 껍데기 벗어던지고 독립한 내 정보 불러오기 함수!
  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    myUuid = user.id; // 아까 추가했던 내 진짜 아이디 저장!

    // 👇 🌟 [여기 새로 추가!!] 내 DB 프로필을 실시간으로 감시하는 CCTV!
    Supabase.instance.client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', user.id)
        .listen((List<Map<String, dynamic>> data) {
          // DB에 변화가 생기면(누가 돈을 보내면) 자동으로 여기가 실행됨!
          if (data.isNotEmpty) {
            if (mounted) {
              // 화면이 살아있을 때만 UI 업데이트!
              setState(() {
                myCoin = data[0]['coin'] ?? myCoin;
              });
            }
          }
        });
    // 👆 여기까지 CCTV 설치 끝!

    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        setState(() {
          myId = user.email!.split('@')[0];
          avatarName = data['avatar_name'] ?? '친구';
          statusMsg = data['status_msg'] ?? '반가워!';
          myNickname = data['nickname'] ?? myId;
          myCoin = data['coin'] ?? 100;
          final rawHistory = data['last_gift_date'];
          if (rawHistory != null && rawHistory.toString().isNotEmpty) {
            try {
              myGiftHistory = jsonDecode(rawHistory); // 압축 풀기!
            } catch (e) {
              myGiftHistory = {};
            }
          }
          final rawQuest = data['quest_status'];
          if (rawQuest != null && rawQuest.toString().isNotEmpty) {
            myQuestStatus = rawQuest is String
                ? jsonDecode(rawQuest)
                : rawQuest;
          }
        });

        _achieveQuest('attendance');
        //print("서버 데이터 로딩 완료: $myNickname, $myCoin🪙");
      } else {
        // 🌟 2. 신규 유저라면?
        // 프로필 생성
        await Supabase.instance.client.from('profiles').insert({
          'id': user.id,
          'nickname': user.email!.split('@')[0],
          'avatar_name': '친구', // 기본 아바타 설정
          'status_msg': '반가워!',
          'coin': 100,
        });

        // 🌟 [추가] '친구' 아바타를 도감 데이터에도 넣어주기!
        await Supabase.instance.client.from('user_avatars').insert({
          'user_id': user.id,
          'avatar_name': '친구',
        });

        setState(() {
          myId = user.email!.split('@')[0];
          myNickname = myId;
          avatarName = '친구';
          statusMsg = '반가워!';
          myCoin = 100;
        });
        //print("신규 유저 및 기본 도감 생성 완료!");
        _achieveQuest('attendance');
      }
    } catch (e) {
      //print("프로필 로딩 에러: $e");
    }
  }

  void _updatePosition() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    setState(() {
      posX += speedX;
      posY += speedY;

      // 화면 벽 튕기기 로직
      if (posX <= 0 || posX >= screenWidth - avatarSize) {
        speedX = -speedX;
        posX = posX <= 0 ? 0 : screenWidth - avatarSize;
      }
      if (posY <= 0 || posY >= screenHeight - avatarSize) {
        speedY = -speedY;
        posY = posY <= 0 ? 0 : screenHeight - avatarSize;
      }

      // 🧹 유령 청소기: 2초 이상 소식 없는 유저 삭제
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      otherUsers.removeWhere((key, user) {
        final lastSeen = user['last_seen'] ?? currentTime;
        return currentTime - lastSeen > 2000;
      });
    });

    // 🚀 내 정보를 실시간으로 방송!
    if (myId != '로딩중...' && _room != null) {
      frameCount++;
      //if (frameCount % 50 == 0) print("📡 무전 발사 시도 중... 현재 ID: $myId");
      if (frameCount % 5 == 0) {
        //print("🚀 [발사] 내 정보 무전 쏘는 중! (내 ID: $myId)");
        // 0.1초마다 발사
        _room!.sendBroadcastMessage(
          event: 'move',
          payload: {
            'id': myId,
            'nickname': myNickname,
            'avatar_name': avatarName,
            'status_msg': statusMsg,
            'x': posX,
            'y': posY,
            'chat_msg': myChatMsg, // 💬 채팅 메시지도 같이 쏴주기!
            'rotation': myRotation,
            //'uuid': myUuid,
            'uuid': Supabase.instance.client.auth.currentUser?.id,
          },
        );
      }
    }
  }

  void _showEditStatusDialog() {
    TextEditingController controller = TextEditingController(text: statusMsg);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            '상메 바꾸기 💬',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "오늘 기분 어때?"),
            maxLength: 20,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소', style: TextStyle(color: Colors.grey)),
            ),

            // 👇 여기서부터 덮어씌우기! (저장 버튼 부분)
            // 상메 저장 버튼 부분!
            ElevatedButton(
              onPressed: () async {
                final user = Supabase.instance.client.auth.currentUser;
                if (user != null) {
                  try {
                    await Supabase.instance.client.from('profiles').upsert({
                      'id': user.id,
                      'nickname': myNickname, // 원래 있던 닉네임
                      'avatar_name': avatarName, // 원래 있던 아바타
                      'status_msg': controller.text, // 🌟 방금 적은 상메!
                      'coin': myCoin, // 원래 있던 코인
                    });

                    setState(() => statusMsg = controller.text);
                    _achieveQuest('chat');
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('💬 상메 저장 성공!')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('에러 났어 ㅠㅠ : $e')));
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
              ),
              child: const Text('저장!', style: TextStyle(color: Colors.white)),
            ),

            // 👆 여기까지!
          ],
        );
      },
    );
  }

  // 🌟 닉네임 변경 팝업!
  void _showEditNicknameDialog() {
    TextEditingController controller = TextEditingController(text: myNickname);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            '닉네임 설정 🏷️',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "멋진 닉네임을 지어봐!"),
            maxLength: 8,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            // 닉네임 저장 버튼 부분!
            ElevatedButton(
              onPressed: () async {
                final user = Supabase.instance.client.auth.currentUser;
                if (user != null) {
                  try {
                    // 🌟 update 대신 upsert를 써서 더 확실하게 저장!
                    await Supabase.instance.client.from('profiles').upsert({
                      'id': user.id,
                      'nickname': controller.text, // 🌟 방금 적은 닉네임!
                      'avatar_name': avatarName, // 원래 있던 아바타
                      'status_msg': statusMsg, // 원래 있던 상메
                      'coin': myCoin, // 원래 있던 코인
                    });

                    setState(() => myNickname = controller.text);
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('🏷️ 닉네임 저장 성공!')),
                    );
                  } catch (e) {
                    // 🚨 에러 나면 화면에 띄워줘서 바로 확인할 수 있게!
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('에러 났어 ㅠㅠ : $e')));
                  }
                }
              },
              child: const Text('저장!'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Stack(
        children: [
          // 1. 배경 이미지
          Positioned.fill(
            child: Image.asset('assets/plaza_bg.png', fit: BoxFit.cover),
          ),

          // 🌟 2. 상단 UI (닉네임 & 코인) 다시 살리기!
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "🏷️ $myNickname",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "🪙 $myCoin",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // 🌟 3. 다른 유저들 띄우기 (닉네임 위치 & 아바타 노출)
          ...otherUsers.values.map((user) {
            return Positioned(
              left: (user['x'] as num?)?.toDouble() ?? 0.0,
              top: (user['y'] as num?)?.toDouble() ?? 0.0,
              child: Column(
                children: [
                  // 말풍선
                  if (user['chat_msg'] != null &&
                      user['chat_msg'].toString().isNotEmpty)
                    _buildChatBubble(user['chat_msg'], Colors.black),

                  // 아바타 터치 시 프로필!
                  GestureDetector(
                    onTap: () => _showUserProfileDialog(user, false),
                    child: _buildAvatarCircle(
                      user['avatar_name'],
                      (user['rotation'] as num?)?.toDouble() ?? 0.0,
                    ),
                  ),

                  const SizedBox(height: 8),
                  // '닉네임'의 '아바타이름' (상메 삭제!)
                  _buildNameTag(
                    "${user['nickname']}의 ${user['avatar_name'] ?? '친구'}",
                  ),
                ],
              ),
            );
          }),

          // 🌟 4. 내 캐릭터 그리기 (터치 범위 & 레이아웃 수정)
          Positioned(
            left: posX,
            top: posY,
            child: Column(
              children: [
                // 내 말풍선
                if (myChatMsg.isNotEmpty)
                  _buildChatBubble(myChatMsg, Colors.blueAccent),

                // 내 아바타 터치 시 프로필! (여기서 상메/닉네임 수정 가능!)
                GestureDetector(
                  onTap: () => _showUserProfileDialog({
                    'nickname': myNickname,
                    'avatar_name': avatarName,
                    'status_msg': statusMsg,
                  }, true),
                  child: _buildAvatarCircle(avatarName, myRotation),
                ),

                const SizedBox(height: 8),
                // '닉네임'의 '아바타이름'
                _buildNameTag("$myNickname의 $avatarName"),
              ],
            ),
          ),
          _buildQuestBoard(),

          // 🌟 5. 하단 버튼 3대장
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 하단 버튼 Row 안쪽에 추가!
                _buildQuestButton(Icons.refresh, "빙글빙글", _startSpinEmote),
                const SizedBox(width: 20),
                // 1. 채팅 쓰기 버튼
                _buildQuestButton(Icons.chat_bubble, "채팅 치기", _showChatDialog),
                const SizedBox(width: 20),

                // 2. 도감 버튼
                _buildQuestButton(Icons.menu_book, "도감 보기", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CollectionScreen(
                        onSelect: (selectedName) async {
                          final user =
                              Supabase.instance.client.auth.currentUser;
                          await Supabase.instance.client
                              .from('profiles')
                              .update({'avatar_name': selectedName})
                              .eq('id', user!.id);
                          setState(() {
                            avatarName = selectedName;
                          });
                        },
                      ),
                    ),
                  );
                }),
                const SizedBox(width: 20),

                // 3. 가챠 버튼
                _buildQuestButton(Icons.auto_awesome, "가챠 (30🪙)", () async {
                  if (myCoin < 30) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('코인이 부족해! 퀘스트를 깨봐! 🪙')),
                    );
                    return;
                  }
                  final newCoin = myCoin - 30;
                  final user = Supabase.instance.client.auth.currentUser;
                  try {
                    await Supabase.instance.client
                        .from('profiles')
                        .update({'coin': newCoin})
                        .eq('id', user!.id);
                    setState(() {
                      myCoin = newCoin;
                      showGacha = true;
                    });
                  } catch (e) {
                    //print("코인 결제 에러: $e");
                  }
                }),
              ],
            ),
          ),

          // 🌟 6. 가챠 창 소환!
          if (showGacha)
            GachaOverlay(
              onResult: (grade, imageName) async {
                final user = Supabase.instance.client.auth.currentUser;
                if (user == null) return;
                try {
                  final existing = await Supabase.instance.client
                      .from('user_avatars')
                      .select()
                      .eq('user_id', user.id)
                      .eq('avatar_name', imageName);

                  if ((existing as List).isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('아잇... 중복이다! "$imageName" 이미 있어! 😱'),
                      ),
                    );
                  } else {
                    await Supabase.instance.client.from('user_avatars').insert({
                      'user_id': user.id,
                      'avatar_name': imageName,
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '🎉 오예! 새로운 "$imageName" 도감에 저장 완료! (-30🪙)',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  //print("DB 작업 중 에러: $e");
                }
              },
              onClose: () => setState(() => showGacha = false),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // 🌟 아래는 UI를 예쁘게 만들어주는 도우미 함수들! 🌟
  // ==========================================

  Widget _buildQuestButton(IconData icon, String label, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          onPressed: onTap,
          backgroundColor: Colors.white,
          child: Icon(icon, color: Colors.blueAccent),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  // 💬 말풍선 그리기 도우미
  Widget _buildChatBubble(String msg, Color themeColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        // 👇 한쪽 모서리만 뾰족하게 해서 "말하고 있는 느낌" 주기!
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        ),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.3), // 테마색으로 은은한 광채 효과!
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        msg,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: themeColor, // 글씨색도 테마에 맞게!
          fontSize: 13,
        ),
      ),
    );
  }

  // 👤 원형 아바타 그리기 도우미
  // 👤 원형 아바타 그리기 도우미 (회전 기능 추가!)
  Widget _buildAvatarCircle(String imgName, double rotation) {
    return Transform.rotate(
      angle: rotation, // 🌟 전달받은 각도만큼 회전!
      child: Container(
        width: avatarSize,
        height: avatarSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ShaderMask(
          shaderCallback: (rect) => const RadialGradient(
            colors: [Colors.black, Colors.black, Colors.transparent],
            stops: [0.0, 0.7, 1.0],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: ClipOval(
            child: Image.asset('assets/$imgName.png', fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }

  // 🏷️ 네임택 그리기 도우미
  Widget _buildNameTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7), // 👈 어두운 반투명 배경으로 변경!
        borderRadius: BorderRadius.circular(20), // 👈 완전한 알약(Pill) 모양
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white, // 👈 글씨는 하얗게 해서 대비 확실히!
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  // 🌟 프로필 팝업 띄우기 함수!
  void _showUserProfileDialog(Map<String, dynamic> targetUser, bool isMe) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/${targetUser['avatar_name'] ?? '친구'}.png',
              height: 100,
            ),
            const SizedBox(height: 15),
            Text(
              "🏷️ ${targetUser['nickname']}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "💬 ${targetUser['status_msg']}",
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 20),
            // 남의 프로필이면 코인 선물 버튼 표시!
            if (!isMe)
              ElevatedButton.icon(
                onPressed: () async {
                  final targetUuid = targetUser['uuid'];
                  if (targetUuid == null) return;

                  final today = DateTime.now().toString().substring(0, 10);
                  if (myGiftHistory[targetUuid] == today) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '🙅‍♀️ ${targetUser['nickname']}에겐 오늘 이미 선물을 보냈어! 내일 또 주자! ⏳',
                        ),
                      ),
                    );
                    return;
                  }

                  final user = Supabase.instance.client.auth.currentUser;

                  // 👇 🌟 [핵심 1] 팝업 닫기 전에 알림 띄울 메신저를 미리 찜해두기!
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context); // 이제 안심하고 팝업 닫기!

                  try {
                    // 장부 기록 및 DB 업데이트
                    myGiftHistory[targetUuid] = today;
                    await Supabase.instance.client
                        .from('profiles')
                        .update({'last_gift_date': jsonEncode(myGiftHistory)})
                        .eq('id', user!.id);

                    final targetData = await Supabase.instance.client
                        .from('profiles')
                        .select('coin')
                        .eq('id', targetUuid)
                        .single();
                    final targetNewCoin = (targetData['coin'] as int) + 30;
                    await Supabase.instance.client
                        .from('profiles')
                        .update({'coin': targetNewCoin})
                        .eq('id', targetUuid);

                    // 🌟 [핵심 2] 무전기에 "너 30코인 추가해!" 라고 정보 담아 쏘기
                    _room!.sendBroadcastMessage(
                      event: 'gift_received',
                      payload: {
                        'target_uuid': targetUuid,
                        'sender_nickname': myNickname,
                        'added_coin': 30, // 👈 코인 정보 추가!
                      },
                    );

                    // 👇 🌟 [핵심 3] 아까 챙겨둔 메신저로 내 화면에 성공 알림 띄우기!
                    messenger.showSnackBar(
                      const SnackBar(content: Text('🎁 30 전송 완료!')),
                    );
                    _achieveQuest('gift');
                  } catch (e) {
                    //print('무료 선물 에러: $e');
                  }
                },
                icon: const Icon(Icons.card_giftcard, color: Colors.white),
                label: const Text(
                  '하루 한 번! 30🪙 쏘기',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  foregroundColor: Colors.white,
                ),
              )
            else
              // 🌟 [내 프로필] 닉네임/상메 수정 버튼 보여주기! (아까랑 완전 똑같음!)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // 프로필 창 닫고
                      _showEditNicknameDialog(); // 🏷️ 닉네임 수정 소환!
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('닉네임'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // 프로필 창 닫고
                      _showEditStatusDialog(); // 💬 상메 수정 소환!
                    },
                    icon: const Icon(Icons.chat, size: 18),
                    label: const Text('상메'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // 🌟 [추가] 일일 퀘스트 목록 그려주는 함수!
  Widget _buildQuestBoard() {
    return Positioned(
      top: 90, // 화면 위쪽 코인 UI 바로 아래!
      right: 20, // 화면 오른쪽 딱 붙이기!
      width: 250,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5), // 반투명 검은색 배경
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.amber.withOpacity(0.5),
            width: 2,
          ), // 금테두리 촤라락✨
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📜 일일 퀘스트',
              style: TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            _buildQuestItem('출석체크 (20🪙)', 'attendance', '출석체크'),
            _buildQuestItem('하루 첫 채팅 (20🪙)', 'chat', '하루 첫 채팅'),
            _buildQuestItem('친구에게 선물 (20🪙)', 'gift', '친구에게 선물하기'),
          ],
        ),
      ),
    );
  }

  // 🌟 퀘스트 항목 1개(체크박스 + 글씨) 그려주는 도우미 함수
  Widget _buildQuestItem(String title, String questKey, String questName) {
    final today = DateTime.now().toString().substring(0, 10);
    bool isDone = myQuestStatus['${questKey}_done'] == today;
    bool isClaimed = myQuestStatus['${questKey}_claimed'] == today;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            isClaimed ? Icons.check_circle : Icons.circle_outlined,
            color: isClaimed ? Colors.greenAccent : Colors.white70,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isClaimed ? Colors.white54 : Colors.white,
                decoration: isClaimed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),

          // 🌟 [받기] 버튼 등장 조건! (달성은 했지만 아직 안 받았을 때)
          if (isDone && !isClaimed)
            SizedBox(
              height: 25,
              child: ElevatedButton(
                onPressed: () => _claimReward(questKey, questName),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: const Text('받기'),
              ),
            ),
        ],
      ),
    );
  }

  // 🌟 채팅 치기 팝업 함수!
  void _showChatDialog() {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('💬 광장에 외치기'),
        content: TextField(
          controller: controller,
          maxLength: 20,
          decoration: const InputDecoration(hintText: "무슨 말을 할까? (3초 뒤 사라짐!)"),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              setState(() => myChatMsg = controller.text);
              _achieveQuest('chat');
              Navigator.pop(context);
              _chatTimer?.cancel();
              _chatTimer = Timer(const Duration(seconds: 3), () {
                setState(() => myChatMsg = '');
              });
            },
            child: const Text('외치기!'),
          ),
        ],
      ),
    );
  }

  void _startSpinEmote() {
    if (isSpinning) return; // 이미 도는 중이면 무시!

    setState(() => isSpinning = true);

    // 0.02초마다 각도를 조금씩 더해서 회전시키기!
    Timer.periodic(const Duration(milliseconds: 20), (timer) {
      setState(() {
        myRotation += 0.2; // 회전 속도 조절
      });

      // 한 바퀴(약 6.28 라디안) 이상 돌면 멈추기
      if (myRotation >= 6.28) {
        timer.cancel();
        setState(() {
          isSpinning = false;
          myRotation = 0.0; // 각도 초기화
        });
      }
    });
  }

  // 🌟 1. 퀘스트 조건 달성 체크 (보상은 아직 안 줌!)
  void _achieveQuest(String questKey) {
    final today = DateTime.now().toString().substring(0, 10);

    // 이미 달성했거나 수령했으면 무시
    if (myQuestStatus['${questKey}_done'] == today) return;

    setState(() {
      myQuestStatus['${questKey}_done'] = today; // '달성' 도장 쾅!
    });

    // DB에 달성 상태 저장
    _saveQuestStatus();
  }

  // 🌟 2. [받기] 버튼 눌러서 코인 챙기기!
  Future<void> _claimReward(String questKey, String questName) async {
    final today = DateTime.now().toString().substring(0, 10);

    // 이미 받았으면 무시
    if (myQuestStatus['${questKey}_claimed'] == today) return;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      setState(() {
        myQuestStatus['${questKey}_claimed'] = today; // '수령' 도장 쾅!
        myCoin += 20; // 💰 코인 추가!
      });

      // DB 업데이트
      await Supabase.instance.client
          .from('profiles')
          .update({'coin': myCoin, 'quest_status': myQuestStatus})
          .eq('id', user.id);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('💰 $questName 보상 20코인 획득!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      //print('보상 수령 에러: $e');
    }
  }

  // 🌟 3. 공통 저장 함수
  Future<void> _saveQuestStatus() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    await Supabase.instance.client
        .from('profiles')
        .update({'quest_status': myQuestStatus})
        .eq('id', user.id);
  }
}
