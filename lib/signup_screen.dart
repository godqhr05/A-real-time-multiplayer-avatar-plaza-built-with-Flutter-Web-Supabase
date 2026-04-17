import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _idController = TextEditingController();
  final _pwController = TextEditingController();

  // 🚀 대망의 회원가입 함수!
  Future<void> _handleSignup() async {
    final id = _idController.text.trim();
    final password = _pwController.text.trim();

    // 1. 빈칸 검사
    if (id.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('아이디랑 비번 다 써야지! 🤨')));
      return;
    }

    // 2. 가짜 이메일 생성 (로그인이랑 똑같이!)
    final fakeEmail = "$id@ff.com";

    try {
      // 3. Supabase 서버에 "얘 가입시켜줘!" 하고 쏘기
      await Supabase.instance.client.auth.signUp(
        email: fakeEmail,
        password: password,
      );

      // 4. 가입 성공하면 축하해주고 로그인 화면으로 쫓아내기(?)
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('🎉 가입 완료! 이제 로그인해 봐!')));
        Navigator.pop(context); // 이전 화면(로그인)으로 돌아가는 마법의 코드!
      }
    } on AuthException catch (e) {
      // Supabase가 보내는 진짜 에러 메시지를 분석해서 알려줌!
      if (mounted) {
        String errorMsg = '가입 실패! 🥲';
        if (e.message.contains('already registered')) {
          errorMsg = '이미 누군가 쓰고 있는 아이디야! 다른 걸로 해봐 🤨';
        } else if (e.message.contains(
          'Password should be at least 6 characters',
        )) {
          errorMsg = '비밀번호는 6자리 이상으로 꽉꽉 채워줘! 🔒';
        } else {
          errorMsg = '앗! 알 수 없는 에러: ${e.message}'; // 뭔지 모를 땐 진짜 에러 띄우기
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMsg)));
      }
    } catch (e) {
      //print("예상치 못한 에러: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text('친구 등록하기 🐣'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black, // 뒤로가기 버튼 색상
      ),
      body: Center(
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "새로운 회원 등록 😈",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              TextField(
                controller: _idController,
                decoration: InputDecoration(
                  labelText: '만들 아이디',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.person_add),
                ),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _pwController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: '비밀번호 (6자리 이상!)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleSignup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, // 가입 버튼은 초록색으로 포인트!
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "가입 완료!",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
