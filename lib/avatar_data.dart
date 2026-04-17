// 아바타 등급과 이름을 담은 클래스
class AvatarInfo {
  final String name;
  final String grade; // S+, A, B 등등
  final String imagePath;

  AvatarInfo({
    required this.name,
    required this.grade,
    required this.imagePath,
  });
}

// 🌟 우리가 뽑을 수 있는 아바타 전체 목록!
final List<AvatarInfo> allAvatars = [
  AvatarInfo(name: '기본 친구', grade: 'Normal', imagePath: 'assets/친구.png'),
  AvatarInfo(name: '플레이브', grade: 'S+', imagePath: 'assets/플레이브.png'),
  AvatarInfo(name: '예라인', grade: 'A', imagePath: 'assets/예라인.png'),
  AvatarInfo(name: '노라인', grade: 'A', imagePath: 'assets/노라인.png'),
  AvatarInfo(name: '밤라인', grade: 'A', imagePath: 'assets/밤라인.png'),
  AvatarInfo(name: '예준', grade: 'B', imagePath: 'assets/예준.png'),
  AvatarInfo(name: '노아', grade: 'B', imagePath: 'assets/노아.png'),
  AvatarInfo(name: '밤비', grade: 'B', imagePath: 'assets/밤비.png'),
  AvatarInfo(name: '은호', grade: 'B', imagePath: 'assets/은호.png'),
  AvatarInfo(name: '하민', grade: 'B', imagePath: 'assets/하민.png'),
];
