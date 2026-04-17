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
  AvatarInfo(name: '멋쟁이현', grade: 'S+', imagePath: 'assets/멋쟁이현.png'),
  AvatarInfo(name: '권니오', grade: 'S+', imagePath: 'assets/권니오.png'),
  AvatarInfo(name: '곤지암건호', grade: 'S+', imagePath: 'assets/곤지암건호.png'),
  AvatarInfo(name: '가족사진', grade: 'S+', imagePath: 'assets/가족사진.png'),
  AvatarInfo(name: '에일리언진수', grade: 'S+', imagePath: 'assets/에일리언진수.png'),
  AvatarInfo(name: '기절성현', grade: 'S+', imagePath: 'assets/기절성현.png'),
  AvatarInfo(name: '헤헤기호', grade: 'A', imagePath: 'assets/헤헤기호.png'),
  AvatarInfo(name: '흑백성현', grade: 'A', imagePath: 'assets/흑백성현.png'),
  AvatarInfo(name: '찌릿건호', grade: 'A', imagePath: 'assets/찌릿건호.png'),
  AvatarInfo(name: '이잉이현', grade: 'A', imagePath: 'assets/이잉이현.png'),
  AvatarInfo(name: '꿀잠건호&승혁', grade: 'A', imagePath: 'assets/꿀잠건호&승혁.png'),
  AvatarInfo(name: '건호기호사이', grade: 'A', imagePath: 'assets/건호기호사이.png'),
  AvatarInfo(name: '팝콘용현', grade: 'A', imagePath: 'assets/팝콘용현.png'),
  AvatarInfo(name: '오리진수', grade: 'A', imagePath: 'assets/오리진수.png'),
  AvatarInfo(name: '두쫀예', grade: 'A', imagePath: 'assets/두쫀예.png'),
  AvatarInfo(name: '모래기호', grade: 'B', imagePath: 'assets/모래기호.png'),
  AvatarInfo(name: '벚꽃기호', grade: 'B', imagePath: 'assets/벚꽃기호.png'),
  AvatarInfo(name: '창가기호', grade: 'B', imagePath: 'assets/창가기호.png'),
  AvatarInfo(name: '유아기호', grade: 'B', imagePath: 'assets/유아기호.png'),
  AvatarInfo(name: '유령기호', grade: 'B', imagePath: 'assets/유령기호.png'),
  AvatarInfo(name: '틈새기호', grade: 'B', imagePath: 'assets/틈새기호.png'),
  AvatarInfo(name: '신나기호', grade: 'B', imagePath: 'assets/신나기호.png'),
  AvatarInfo(name: '부담이현', grade: 'B', imagePath: 'assets/부담이현.png'),
  AvatarInfo(name: '만족기호', grade: 'B', imagePath: 'assets/만족기호.png'),
  AvatarInfo(name: '키움예서&가현', grade: 'B', imagePath: 'assets/키움예서&가현.png'),
  AvatarInfo(name: '빠샤건호', grade: 'B', imagePath: 'assets/빠샤건호.png'),
  AvatarInfo(name: '단추성현', grade: 'B', imagePath: 'assets/단추성현.png'),
  AvatarInfo(name: '거만성현', grade: 'B', imagePath: 'assets/거만성현.png'),
  AvatarInfo(name: '빵긋건호', grade: 'B', imagePath: 'assets/빵긋건호.png'),
  AvatarInfo(name: '마스크진수', grade: 'B', imagePath: 'assets/마스크진수.png'),
  AvatarInfo(name: '꿀꺽가현', grade: 'B', imagePath: 'assets/꿀꺽가현.png'),
];
