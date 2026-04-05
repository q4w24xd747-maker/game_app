import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

String playerName = "";
int highScore = 0;

// ---------------- APP ----------------
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: LoginPage());
  }
}

// ---------------- LOGIN ----------------
class LoginPage extends StatelessWidget {
  final TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "PIXEL HEROES",
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: controller,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Enter your name",
                  hintStyle: TextStyle(color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.cyanAccent),
                  ),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  playerName = controller.text;
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HomePage()),
                  );
                },
                child: Text("ENTER"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- HOME ----------------
class HomePage extends StatelessWidget {
  final heroes = [
    {"name": "Red Robot", "color": Colors.red}, // IronMan-inspired
    {"name": "Web Jumper", "color": Colors.blue}, // Spider-Man-inspired
    {"name": "Shield Guard", "color": Colors.green}, // Captain America-inspired
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text("Home")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Welcome $playerName",
            style: TextStyle(color: Colors.white, fontSize: 22),
          ),
          SizedBox(height: 20),
          Text(
            "Choose your hero:",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: heroes.map((hero) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GamePage(
                        heroName: hero["name"] as String,
                        heroColor: hero["color"] as Color,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 60,
                  height: 60,
                  color: hero["color"] as Color,
                  child: Center(
                    child: Text(
                      (hero["name"] as String).split(" ")[0],
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 30),
          ElevatedButton(
            child: Text("PROFILE"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------- GAME ----------------
class GamePage extends StatefulWidget {
  final String heroName;
  final Color heroColor;

  GamePage({required this.heroName, required this.heroColor});

  @override
  _GamePageState createState() => _GamePageState();
}

class Enemy {
  double x;
  double y;
  Color color;
  Enemy(this.x, this.y, this.color);
}

class _GamePageState extends State<GamePage> {
  double playerX = 0;
  double playerY = 0;
  int score = 0;
  bool isGameOver = false;
  Random random = Random();
  List<Enemy> enemies = [];

  Timer? gameLoop;

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    enemies.clear();
    score = 0;
    isGameOver = false;
    playerX = 0;
    playerY = 0;

    gameLoop = Timer.periodic(Duration(milliseconds: 100), (_) {
      setState(() {
        // Спавн врагов
        if (random.nextDouble() < 0.3) {
          double ex = random.nextDouble() * 2 - 1; // -1..1
          double ey = -1;
          Color ec = [
            Colors.purple,
            Colors.orange,
            Colors.red,
          ][random.nextInt(3)];
          enemies.add(Enemy(ex, ey, ec));
        }

        // Движение врагов вниз
        enemies.forEach((e) => e.y += 0.1);

        // Проверка столкновений
        for (var e in enemies) {
          if ((playerX - e.x).abs() < 0.1 && (playerY - e.y).abs() < 0.1) {
            isGameOver = true;
            gameLoop?.cancel();
          }
        }

        // Убираем врагов за экраном
        enemies.removeWhere((e) => e.y > 1);

        score++;
        if (score > highScore) highScore = score;
      });
    });
  }

  void move(double dx, double dy) {
    if (!isGameOver)
      setState(() {
        playerX += dx;
        playerY += dy;
        if (playerX > 1) playerX = 1;
        if (playerX < -1) playerX = -1;
        if (playerY > 1) playerY = 1;
        if (playerY < -1) playerY = -1;
      });
  }

  void restart() {
    startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: isGameOver ? restart : null,
        child: Stack(
          children: [
            // Игрок
            Align(
              alignment: Alignment(playerX, playerY),
              child: Container(width: 40, height: 40, color: widget.heroColor),
            ),

            // Враги
            ...enemies.map((e) {
              return Align(
                alignment: Alignment(e.x, e.y),
                child: Container(width: 30, height: 30, color: e.color),
              );
            }),

            // Счёт
            Positioned(
              top: 40,
              left: 20,
              child: Text(
                "Score: $score",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
            Positioned(
              top: 70,
              left: 20,
              child: Text(
                "High: $highScore",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),

            // Game over
            if (isGameOver)
              Center(
                child: Text(
                  "GAME OVER\nTap to Restart",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Управление
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton(
                    onPressed: () => move(-0.2, 0),
                    child: Icon(Icons.arrow_left),
                    backgroundColor: Colors.cyanAccent,
                  ),
                  FloatingActionButton(
                    onPressed: () => move(0.2, 0),
                    child: Icon(Icons.arrow_right),
                    backgroundColor: Colors.cyanAccent,
                  ),
                  FloatingActionButton(
                    onPressed: () => move(0, -0.2),
                    child: Icon(Icons.arrow_upward),
                    backgroundColor: Colors.cyanAccent,
                  ),
                  FloatingActionButton(
                    onPressed: () => move(0, 0.2),
                    child: Icon(Icons.arrow_downward),
                    backgroundColor: Colors.cyanAccent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isGameOver
          ? FloatingActionButton(
              onPressed: restart,
              child: Icon(Icons.replay),
              backgroundColor: Colors.redAccent,
            )
          : null,
    );
  }
}

// ---------------- PROFILE ----------------
class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text("Profile")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Player: $playerName",
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
            SizedBox(height: 10),
            Text(
              "High Score: $highScore",
              style: TextStyle(color: Colors.cyanAccent, fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}
