ArrayList<PVector> plants;
ArrayList<Criatura> eaters;
ArrayList<Criatura> depredators;
ArrayList<MarcaMuerte> muertes;

int maxPlants = 115;
int maxEaters = 45;
int genMaxEater = 1;
int genMaxDepredator = 1;
int muertosPorHambre = 0;

int fpsActual = 30;
boolean pausado = false;

void setup() {
  size(850, 750);
  frameRate(fpsActual);
  colorMode(HSB, 360, 100, 100, 100);
  iniciarEcosistema();
}

void iniciarEcosistema() {
  plants = new ArrayList<PVector>();
  eaters = new ArrayList<Criatura>();
  depredators = new ArrayList<Criatura>();
  muertes = new ArrayList<MarcaMuerte>();

  genMaxEater = 1;
  genMaxDepredator = 1;
  muertosPorHambre = 0;

  for (int i = 0; i < 85; i++) {
    generarPlanta();
  }

  for (int i = 0; i < 18; i++) {
    eaters.add(new Criatura(random(40, width - 40), random(40, height - 40), false, 1));
  }

  for (int i = 0; i < 6; i++) {
    depredators.add(new Criatura(random(40, width - 40), random(40, height - 40), true, 1));
  }
}

void generarPlanta() {
  if (plants.size() < maxPlants) {
    plants.add(new PVector(random(25, width - 25), random(25, height - 25)));
  }
}

void draw() {
  background(0, 0, 100);

  if (!pausado) {
    if (frameCount % 5 == 0) {
      generarPlanta();
    }
  }

  for (int i = muertes.size() - 1; i >= 0; i--) {
    MarcaMuerte m = muertes.get(i);
    m.dibujar();
    if (!pausado && m.opacidad <= 0) {
      muertes.remove(i);
    }
  }

  noStroke();
  fill(130, 85, 65);
  for (PVector p : plants) {
    circle(p.x, p.y, 6);
  }

  ArrayList<Criatura> nuevosEaters = new ArrayList<Criatura>();
  for (int i = eaters.size() - 1; i >= 0; i--) {
    Criatura e = eaters.get(i);
    if (!pausado) {
      e.actualizarEater(plants, depredators, eaters);

      for (int j = plants.size() - 1; j >= 0; j--) {
        if (dist(e.x, e.y, plants.get(j).x, plants.get(j).y) < 11) {
          plants.remove(j);
          e.energia = min(200, e.energia + 32);
        }
      }

      int poblacionProyectada = eaters.size() + nuevosEaters.size();
      if (e.energia >= 185 && poblacionProyectada < maxEaters) {
        e.energia *= 0.45;
        int nuevaGen = e.generacion + 1;
        genMaxEater = max(genMaxEater, nuevaGen);
        nuevosEaters.add(new Criatura(e.x + random(-12, 12), e.y + random(-12, 12), false, nuevaGen));
      }

      if (e.energia <= 0) {
        muertes.add(new MarcaMuerte(e.x, e.y));
        muertosPorHambre++;
        eaters.remove(i);
        continue;
      }
    }
    e.dibujar();
  }
  eaters.addAll(nuevosEaters);

  ArrayList<Criatura> nuevosDepredators = new ArrayList<Criatura>();
  for (int i = depredators.size() - 1; i >= 0; i--) {
    Criatura d = depredators.get(i);
    if (!pausado) {
      d.actualizarDepredator(eaters);

      for (int j = eaters.size() - 1; j >= 0; j--) {
        Criatura presa = eaters.get(j);
        if (d.tocaA(presa)) {
          eaters.remove(j);
          d.energia = min(230, d.energia + 75);
          break;
        }
      }

      if (d.energia >= 195 && (depredators.size() + nuevosDepredators.size()) < 16) {
        d.energia *= 0.48;
        int nuevaGen = d.generacion + 1;
        genMaxDepredator = max(genMaxDepredator, nuevaGen);
        nuevosDepredators.add(new Criatura(d.x + random(-12, 12), d.y + random(-12, 12), true, nuevaGen));
      }

      if (d.energia <= 0) {
        muertes.add(new MarcaMuerte(d.x, d.y));
        depredators.remove(i);
        continue;
      }
    }
    d.dibujar();
  }
  depredators.addAll(nuevosDepredators);

  mostrarHUD();
}

void mostrarHUD() {
  textAlign(LEFT, TOP);
  textSize(14);

  fill(130, 90, 55);
  text("Plants: " + plants.size() + " / " + maxPlants, 20, 20);

  fill(205, 90, 75);
  text("Eaters: " + eaters.size() + " / " + maxEaters + "  (Gen Máx: " + genMaxEater + ")", 20, 42);

  fill(0, 90, 80);
  text("Depredators: " + depredators.size() + "  (Gen Máx: " + genMaxDepredator + ")", 20, 64);

  fill(0, 0, 45);
  textSize(12);
  text("Eaters muertos de hambre: " + muertosPorHambre, 20, 90);

  textAlign(RIGHT, TOP);
  fill(0, 0, 35);
  textSize(13);
  text(pausado ? "PAUSADO" : "Velocidad: " + fpsActual + " FPS", width - 20, 20);

  textAlign(LEFT, TOP);
  fill(0, 0, 40);
  textSize(11);
  text("Clic: plantar | R: reiniciar | ESPACIO: pausar | +/-: velocidad", 20, height - 26);
}

void mousePressed() {
  for (int i = 0; i < 6; i++) {
    plants.add(new PVector(constrain(mouseX + random(-20, 20), 15, width - 15),
                           constrain(mouseY + random(-20, 20), 15, height - 15)));
  }
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    iniciarEcosistema();
  } else if (key == ' ') {
    pausado = !pausado;
  } else if (key == '+' || key == '=') {
    fpsActual = min(90, fpsActual + 5);
    frameRate(fpsActual);
  } else if (key == '-' || key == '_') {
    fpsActual = max(5, fpsActual - 5);
    frameRate(fpsActual);
  }
}

class MarcaMuerte {
  float x, y;
  float opacidad = 85;

  MarcaMuerte(float x, float y) {
    this.x = x;
    this.y = y;
  }

  void dibujar() {
    stroke(0, 0, 40, opacidad);
    strokeWeight(1.5);
    line(x - 4, y - 4, x + 4, y + 4);
    line(x + 4, y - 4, x - 4, y + 4);
    if (!pausado) opacidad -= 0.6;
  }
}

class Criatura {
  float x, y;
  boolean esDepredator;
  int generacion;
  float energia;
  float energiaMax;
  float paso;
  float tono;
  int impulsoNacimiento;
  PVector dirInicial;
  ArrayList<PVector> historial;

  Criatura(float x, float y, boolean esDepredator, int generacion) {
    this.x = x;
    this.y = y;
    this.esDepredator = esDepredator;
    this.generacion = generacion;
    this.energia = esDepredator ? 115 : 90;
    this.energiaMax = esDepredator ? 195 : 185;
    this.paso = (esDepredator ? 2.8 : 2.5) + random(-0.2, 0.2);
    this.tono = esDepredator ? 0 : 205;
    this.impulsoNacimiento = esDepredator ? 55 : 0;
    this.dirInicial = PVector.random2D();
    this.historial = new ArrayList<PVector>();
    this.historial.add(new PVector(x, y));
  }

  void actualizarEater(ArrayList<PVector> plantas, ArrayList<Criatura> cazadores, ArrayList<Criatura> companeros) {
    float dx = randomGaussian() * paso;
    float dy = randomGaussian() * paso;

    float huidaX = 0, huidaY = 0;
    for (Criatura c : cazadores) {
      float d = dist(x, y, c.x, c.y);
      if (d < 115 && d > 0) {
        huidaX += ((x - c.x) / d) * map(d, 0, 115, 2.6, 0.4);
        huidaY += ((y - c.y) / d) * map(d, 0, 115, 2.6, 0.4);
      }
    }

    float sepX = 0, sepY = 0;
    int vecinosCercanos = 0;
    for (Criatura otro : companeros) {
      if (otro != this) {
        float d = dist(x, y, otro.x, otro.y);
        if (d < 28 && d > 0) {
          sepX += (x - otro.x) / d;
          sepY += (y - otro.y) / d;
          vecinosCercanos++;
        }
      }
    }

    float radioBusqueda = (energia < 50) ? 210 : 145;
    PVector plantaCercana = null;
    float minDist = radioBusqueda;

    for (PVector p : plantas) {
      float d = dist(x, y, p.x, p.y);
      if (d < minDist) {
        minDist = d;
        plantaCercana = p;
      }
    }

    if (huidaX != 0 || huidaY != 0) {
      dx += huidaX;
      dy += huidaY;
    } else if (plantaCercana != null && minDist > 0) {
      float atraccion = (energia < 50) ? 1.8 : 1.2;
      dx += ((plantaCercana.x - x) / minDist) * atraccion;
      dy += ((plantaCercana.y - y) / minDist) * atraccion;
    }

    dx += sepX * 0.6;
    dy += sepY * 0.6;

    moverYRegistrar(dx, dy);

    float costoHacinamiento = vecinosCercanos * 0.025;
    energia -= (0.16 + costoHacinamiento);
  }

  void actualizarDepredator(ArrayList<Criatura> presas) {
    float factorRapidez = 1.0;
    if (impulsoNacimiento > 0) {
      factorRapidez = map(impulsoNacimiento, 55, 0, 3.2, 1.0);
      impulsoNacimiento--;
    }

    float dx = randomGaussian() * paso * factorRapidez;
    float dy = randomGaussian() * paso * factorRapidez;

    if (impulsoNacimiento > 0) {
      float empuje = map(impulsoNacimiento, 55, 0, 6.5, 0.0);
      dx += dirInicial.x * empuje;
      dy += dirInicial.y * empuje;
    }

    float rangoCaza = map(presas.size(), 5, maxEaters, 150, 240);
    Criatura objetivo = null;
    float minDist = rangoCaza;

    for (Criatura e : presas) {
      float d = dist(x, y, e.x, e.y);
      if (d < minDist) {
        minDist = d;
        objetivo = e;
      }
    }

    if (objetivo != null && minDist > 0) {
      dx += ((objetivo.x - x) / minDist) * (1.4 * factorRapidez);
      dy += ((objetivo.y - y) / minDist) * (1.4 * factorRapidez);
    }

    moverYRegistrar(dx, dy);
    energia -= 0.21;
  }

  void moverYRegistrar(float dx, float dy) {
    x = constrain(x + dx, 12, width - 12);
    y = constrain(y + dy, 12, height - 12);

    int longitudActual = int(map(energia, 0, energiaMax, 6, esDepredator ? 42 : 34));
    longitudActual = max(5, longitudActual);

    historial.add(new PVector(x, y));
    while (historial.size() > longitudActual) {
      historial.remove(0);
    }
  }

  boolean tocaA(Criatura otro) {
    int inicioCuerpo = max(0, otro.historial.size() / 3);
    for (int i = inicioCuerpo; i < otro.historial.size(); i++) {
      PVector seg = otro.historial.get(i);
      if (dist(this.x, this.y, seg.x, seg.y) < 9) return true;
    }
    return false;
  }

  void dibujar() {
    float saturacion = (energia < 35) ? map(energia, 0, 35, 20, 90) : 90;

    if (esDepredator && impulsoNacimiento > 0) {
      noFill();
      stroke(25, 95, 95, map(impulsoNacimiento, 55, 0, 80, 0));
      strokeWeight(2);
      circle(x, y, 18);
    }

    noFill();
    for (int i = 0; i < historial.size() - 1; i++) {
      PVector p1 = historial.get(i);
      PVector p2 = historial.get(i + 1);
      float prog = map(i, 0, historial.size() - 1, 0.2, 1.0);
      stroke(tono, saturacion, 80, prog * 100);
      strokeWeight(prog * (esDepredator ? 6.5 : 4.8));
      line(p1.x, p1.y, p2.x, p2.y);
    }

    noStroke();
    fill(tono, saturacion, 55);
    circle(x, y, esDepredator ? 8 : 6);

if (generacion > 1) {
fill(0, 0, 25, 85);
textSize(9);
textAlign(CENTER, BOTTOM);
text("G" + generacion, x, y - 6);
}
}
}
