import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'avatar_data.dart';

class CollectionScreen extends StatefulWidget {
  final Function(String) onSelect;
  const CollectionScreen({super.key, required this.onSelect});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  List<String> myInventory = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyAvatars();
  }

  Future<void> _fetchMyAvatars() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final response = await Supabase.instance.client
          .from('user_avatars')
          .select('avatar_name')
          .eq('user_id', user.id);

      setState(() {
        myInventory = (response as List)
            .map((e) => e['avatar_name'] as String)
            .toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  // 🌟 등급별 테두리 색상 정하는 함수
  Color _getBorderColor(String grade, String fileName) {
    if (fileName == '친구') return Colors.transparent; // 기본 캐릭터는 테두리 없음!
    if (grade == 'S+') return Colors.amber; // 노란색
    if (grade == 'A') return Colors.purple; // 보라색
    if (grade == 'B') return Colors.blue; // 파란색
    return Colors.grey; // 나머지는 회색
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text(
          '내 도감 📖',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(15),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.8,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              // ... (위쪽 코드는 그대로)
              itemCount: allAvatars.length,
              itemBuilder: (context, index) {
                final avatar = allAvatars[index];
                final fileName = avatar.imagePath
                    .split('/')
                    .last
                    .split('.')
                    .first;

                // 획득 여부 확인 ('친구'는 무조건 획득!)
                final bool isOwned =
                    (fileName == '친구') || myInventory.contains(fileName);

                return GestureDetector(
                  onTap: () {
                    if (isOwned) {
                      _showSelectionSheet(avatar, fileName);
                    }
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            //color: isOwned ? Colors.white : Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                            border: isOwned && fileName != '친구'
                                ? Border.all(
                                    color: _getBorderColor(
                                      avatar.grade,
                                      fileName,
                                    ),
                                    width: 3,
                                  )
                                : null,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            // 🌟 [여기 수정!] 획득 여부에 따라 다른 이미지 보여주기
                            child: isOwned
                                ? Image.asset(
                                    avatar.imagePath,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    'assets/물음표.png', // 👈 미획득 시 보여줄 이미지!
                                    fit: BoxFit
                                        .contain, // 물음표는 꽉 차는 것보다 예쁘게 보이는 게 좋겠지?
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isOwned ? avatar.name : "???",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isOwned
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isOwned ? Colors.black : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // 선택 팝업 시트
  void _showSelectionSheet(AvatarInfo avatar, String fileName) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "'${avatar.name}'(으)로 변신할래?",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () {
                  widget.onSelect(fileName);
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text(
                  "결정! ✨",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
