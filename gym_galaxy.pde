Table gymData;
ArrayList<Session> sessions = new ArrayList<Session>();
int[] ringRadii;

void setup()
{
  size(800, 800);

  gymData = loadTable("gym.csv", "header");

  if (gymData == null)
  {
    println("Error: gym.csv could not be loaded");
    exit();
    return;
  }

  // Create one Session object per row that has real data
  for (TableRow row : gymData.rows())
  {
    String dur = row.getString("duration");

    // Skip blank rows so empty sessions don't become planets
    if (dur == null || dur.equals(""))
    {
      continue;
    }

    sessions.add(new Session(row));
  }

  println("Loaded " + sessions.size() + " gym sessions");

  placePlanets();
}




void draw()
{
  background(15, 18, 35);

  fill(255);
  textSize(24);
  textAlign(LEFT, TOP);
  text("Gym Galaxy", width / 2, 40);

  // Orbital rings
  noFill();
  stroke(65, 75, 105);
  strokeWeight(1);

  for (int i = 0; i < ringRadii.length; i++)
  {
    circle(width / 2, height / 2, ringRadii[i] * 2);
  }

  drawSun();

  // Each object draws itself
  for (Session s : sessions)
  {
    s.display();
  }

  // Hover labels go last so they sit on top
  for (Session s : sessions)
  {
    if (s.isHovered())
    {
      s.displayLabel();
    }
  }
}



class Session
{
  int number;
  int week;
  int duration;
  String day;
  String date;
  float x, y, size;
  color col;

  Session(TableRow row)
  {
    number = row.getInt("session");
    day = row.getString("day");
    date = row.getString("date");
    duration = row.getInt("duration");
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
}




void placePlanets()
{
  // Sort sessions by date
  for (int i = 1; i < sessions.size(); i++)
  {
    Session current = sessions.get(i);
    int j = i - 1;

    while (j >= 0 && sessions.get(j).date.compareTo(current.date) > 0)
    {
      sessions.set(j + 1, sessions.get(j));
      j--;
    }

    sessions.set(j + 1, current);
  }

  // Work out each session's week number
  String firstDate = sessions.get(0).date;
  int totalWeeks = 1;

  for (Session s : sessions)
  {
    s.week = daysBetween(firstDate, s.date) / 7 + 1;
    totalWeeks = max(totalWeeks, s.week);
  }

  // Find the busiest week: every ring gets this many slots
  int slots = 1;

  for (int week = 1; week <= totalWeeks; week++)
  {
    int count = 0;

    for (Session s : sessions)
    {
      if (s.week == week)
      {
        count++;
      }
    }

    slots = max(slots, count);
  }

  // Ring layout scaled to fit the canvas
  float innerRadius = 75;
  float maxPlanet = 34;
  float outerRadius = min(width, height) / 2 - maxPlanet / 2 - 12;
  float spacing = (outerRadius - innerRadius) / max(1, totalWeeks - 1);

  // Planets never get bigger than the gap between rings
  float biggest = min(maxPlanet, spacing);
  float smallest = biggest * 0.45;

  ringRadii = new int[totalWeeks];

  for (int i = 0; i < totalWeeks; i++)
  {
    ringRadii[i] = round(innerRadius + i * spacing);
  }

  // Size every planet by duration
  for (Session s : sessions)
  {
    s.size = constrain(map(s.duration, 30, 120, smallest, biggest), smallest, biggest);
  }

  // Place planets: same slot spacing on every ring, every second ring shifted by half a slot
  for (int week = 1; week <= totalWeeks; week++)
  {
    int slot = 0;

    for (Session s : sessions)
    {
      if (s.week == week)
      {
        float angleOffset = 0;

        if (week % 2 == 0)
        {
          angleOffset = PI / slots;   // half a slot
        }

        float angle = -HALF_PI + TWO_PI * slot / slots + angleOffset;
        float radius = ringRadii[week - 1];

        s.x = width / 2 + cos(angle) * radius;
        s.y = height / 2 + sin(angle) * radius;

        slot++;
      }
    }
  }
}



// Replaces the long date maths inside your old loop
int daysBetween(String firstDate, String currentDate)
{
  String[] a = split(firstDate, '-');
  String[] b = split(currentDate, '-');

  int firstYear = int(a[0]);
  int currentYear = int(b[0]);

  int diff = 0;

  for (int year = firstYear; year < currentYear; year++)
  {
    diff += isLeapYear(year) ? 366 : 365;
  }

  diff += dayOfYear(currentYear, int(b[1]), int(b[2]))
        - dayOfYear(firstYear, int(a[1]), int(a[2]));

  return diff;
}

// Draws a glowing sun
void drawSun()
{
  noStroke();

  // Outer glow
  fill(255, 150, 40, 20);
  circle(width / 2, height / 2, 110);

  fill(255, 170, 50, 35);
  circle(width / 2, height / 2, 85);

  fill(255, 190, 65, 70);
  circle(width / 2, height / 2, 65);

  // Main sun
  fill(255, 210, 90);
  circle(width / 2, height / 2, 45);

  // Bright centre
  fill(255, 245, 180);
  circle(width / 2, height / 2, 25);
}


// Calculates day number within a year
int dayOfYear(int year, int month, int day)
{
  int[] daysInMonth = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};

  if (isLeapYear(year))
  {
    daysInMonth[1] = 29;
  }

  int totalDays = day;

  for (int i = 0; i < month - 1; i++)
  {
    totalDays += daysInMonth[i];
  }

  return totalDays;
}


// Checks whether a year is a leap year
boolean isLeapYear(int year)
{
  return year % 400 == 0 || (year % 4 == 0 && year % 100 != 0);
}

// Gives each day its own colour
color dayColour(String day)
{
  if (day.equalsIgnoreCase("Monday"))
  {
    return color(255, 100, 100);
  }
  else if (day.equalsIgnoreCase("Tuesday"))
  {
    return color(255, 165, 80);
  }
  else if (day.equalsIgnoreCase("Wednesday"))
  {
    return color(255, 220, 100);
  }
  else if (day.equalsIgnoreCase("Thursday"))
  {
    return color(120, 220, 130);
  }
  else if (day.equalsIgnoreCase("Friday"))
  {
    return color(80, 190, 255);
  }
  else if (day.equalsIgnoreCase("Saturday"))
  {
    return color(170, 120, 255);
  }
  else if (day.equalsIgnoreCase("Sunday"))
  {
    return color(255, 120, 210);
  }

  return color(180);
}
