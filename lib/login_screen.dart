import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'main.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _pwController = TextEditingController();

  // 가현이가 기획한 '아이디만 입력해도 로그인이 되는' 마법의 함수!
  // async를 붙여서 서버 응답을 기다릴 수 있게 만듦!
  Future<void> _handleLogin() async {
    final id = _idController.text.trim();
    final password = _pwController.text.trim();

    if (id.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('아이디랑 비번 다 써야지! 🤨')));
      return;
    }

    // 🤫 우리의 꼼수 가짜 이메일!
    final fakeEmail = "$id@ff.com";

    try {
      // 🚀 Supabase 서버로 로그인 빔 발사!
      // 🌟 ⭕ 정답 코드: 변수에 담지 않고 그냥 일만 시키기!
      await Supabase.instance.client.auth.signInWithPassword(
        email: fakeEmail,
        password: password,
      );

      // ✨ 로그인 성공! (통통 튀는 S+ 광장으로 쫓아내기)
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const PlazaScreen()),
        );
      }
    } catch (e) {
      // 😭 에러 났을 때 (비번 틀림, 아이디 없음 등)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('앗! 아이디나 비번이 틀린 것 같아! 🥲')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Center(
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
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
                "FF 광장 입장 🗝️",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              // 아이디 입력칸
              TextField(
                controller: _idController,
                decoration: InputDecoration(
                  labelText: '아이디',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 15),

              // 비밀번호 입력칸
              TextField(
                controller: _pwController,
                obscureText: true, // 비번 안 보이게!
                decoration: InputDecoration(
                  labelText: '비밀번호',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 25),

              // 로그인 버튼
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "입장하기",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 가입하기 버튼 (이것도 나중에 필요하니까!)
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignupScreen(),
                    ),
                  );
                },
                child: const Text("처음이야? 가입할래! 🐣"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
