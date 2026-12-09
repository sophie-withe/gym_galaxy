class Session
{
  int number;
  int week;
  int duration;
  int busyness, waitingTime, energy, pr;
  String day;
  String date;
  String time;
  String workoutFocus;
  float x, y, size;
  color col;

  Session(TableRow row)
  {
    number = row.getInt("session");
    day = row.getString("day");
    date = row.getString("date");
    duration = row.getInt("duration");
    time = row.getString("time");
    workoutFocus = row.getString("workoutFocus");
    busyness = row.getInt("busyness");
    waitingTime = row.getInt("waitingTime");
    energy = row.getInt("energy");
    pr = int(trim(row.getString("pr")));   // trim: row 8 has a stray space after its value
    col = dayColour(day);
  }

  void display()
  {
    noStroke();
    fill(col);
    circle(x, y, size);
  }

  boolean isHovered()
  {
    return dist(mouseX, mouseY, x, y) <= size / 2;
  }

  void displayLabel()
  {
    rectMode(CENTER);
    fill(15, 18, 35);
    noStroke();
    rect(x, y - size / 2 - 18, 100, 24, 6);

    fill(255);
    textSize(14);
    textAlign(CENTER, CENTER);
    text("Session " + number, x, y - size / 2 - 18);
  }

  // The big detail view
  void displayDetail()
  {
    // Dim the galaxy behind
    rectMode(CORNER);
    noStroke();
    fill(15, 18, 35, 225);
    rect(0, 0, width, height);

    // Glow and big planet
    fill(red(col), green(col), blue(col), 40);
    circle(width / 2, height / 2, bigSize + 50);
    fill(col);
    circle(width / 2, height / 2, bigSize);

    // Only show text once the planet has finished growing
    if (bigSize > 560)
    {
      fill(15, 18, 35);
      textAlign(CENTER, CENTER);

      textSize(40);
      text("Session " + number, width / 2, height / 2 - 220);

      textSize(20);
      text(day + "  " + date + "  " + time, width / 2, height / 2 - 175);

      textSize(24);
      float lineY = height / 2 - 110;
      float gap = 42;

      text("Focus: " + workoutFocus, width / 2, lineY);
      text("Duration: " + duration + " min", width / 2, lineY + gap);
      text("Busyness: " + busyness + " / 3", width / 2, lineY + gap * 2);
      text("Waiting time: " + waitingTime + " min", width / 2, lineY + gap * 3);
      text("Energy: " + energy + " / 3", width / 2, lineY + gap * 4);
      text("PRs: " + pr, width / 2, lineY + gap * 5);

      textSize(16);
      text("Press ESC to return", width / 2, height / 2 + 250);
    }
  }
}
