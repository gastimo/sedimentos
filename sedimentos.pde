import gab.opencv.*;
import processing.video.*;
import java.awt.Rectangle;

Capture video;
OpenCV opencv;
ArrayList<Contour> contours;
ArrayList<Particle> particulas = new ArrayList<Particle>();
ArrayList<Particle> particulas2 = new ArrayList<Particle>();
ArrayList<Particle> particulas3 = new ArrayList<Particle>();

PImage imgenTopo;
PFont fuente;


// --- MEMORIA PARA LA ESTELA ---
ArrayList<PVector> estela = new ArrayList<PVector>();
int largoEstela = 25; 

int thresholdValue = 65; 

void setup() {
  size(1920, 940); // Lado a lado para calibración técnica
  
  imgenTopo = loadImage("topografia.jpg");

  String[] cameras = Capture.list();
  if (cameras.length == 0) {
    println("Error: No hay cámaras.");
    exit();
  } else {
    video = new Capture(this, 640, 480, cameras[1]); 
    video.start();
  }

  opencv = new OpenCV(this, 640, 480);
  
  fuente = createFont("Helvetica",14,true);
}

void draw() {
  if (video.available()) {
    video.read();
  }

  // 1. PROCESAMIENTO
  opencv.loadImage(video);
  opencv.gray();
  
  // Calibración dinámica con el mouse (en la mitad derecha)
  if (mouseX > 640) {
    thresholdValue = (int) map(mouseX, 640, 1280, 0, 255);
  }
  opencv.threshold(thresholdValue);
  contours = opencv.findContours();

  // 2. LÓGICA DE RASTREO Y RÉPLICA
  background(15);
  
  float areaMax = 0;
  Rectangle objetoFisico = null;

  for (Contour c : contours) {
    if (c.area() > areaMax && c.area() > 1000) {
      areaMax = c.area();
      objetoFisico = c.getBoundingBox();
    }
  }

  // 3. RENDERIZADO
  
  
  // 1 DIBUJO DE LA IMAGEN ORIGINAL
  tint(255, 120);
  image(video, 0, 0);
  noTint();
  
  // 2. DIBUJO DE IMAGEN TOPOGRAFICA
  image(imgenTopo, 1280, 0);
  
  // 2. DIBUJO DE LA IMAGEN CON UMBRALES
  image(opencv.getOutput(), 640, 0);
  
  

  if (objetoFisico != null) {
    float cx = objetoFisico.x + objetoFisico.width/2;
    float cy = objetoFisico.y + objetoFisico.height/2;
    
    // Actualizamos la estela
    estela.add(new PVector(cx, cy));
    
    // Dibujamos la réplica virtual sobre el video
    dibujarReplicaVirtual(cx, cy, objetoFisico.width, objetoFisico.height);
  }

  // Mantener el largo de la estela
  if (estela.size() > largoEstela || (objetoFisico == null && estela.size() > 0)) {
    estela.remove(0);
  }

  dibujarEstela(); 
  dibujarMemoria(contours);
  dibujarTecno(contours);
  
}

void dibujarReplicaVirtual(float x, float y, float w, float h) {
  pushMatrix();
  translate(x, y);
  
  // Estética de diseño multimedia: Rectángulo tipo visor HUD
  noFill();
  stroke(0, 255, 200); 
  strokeWeight(2);
  
  // Dibujamos la "caja" que replica el tamaño físico
  rectMode(CENTER);
  rect(0, 0, w, h);
  
  // Detalles en las esquinas para reforzar la sensación de "tracking"
  float cornerSize = w * 0.2;
  strokeWeight(4);
  // Esquina sup izq
  line(-w/2, -h/2, -w/2 + cornerSize, -h/2);
  line(-w/2, -h/2, -w/2, -h/2 + cornerSize);
  // Esquina inf der
  line(w/2, h/2, w/2 - cornerSize, h/2);
  line(w/2, h/2, w/2, h/2 - cornerSize);
  
  popMatrix();
  rectMode(CORNER);
}

void dibujarEstela() {
  noFill();
  for (int i = 0; i < estela.size() - 1; i++) {
    PVector p1 = estela.get(i);
    PVector p2 = estela.get(i + 1);
    
    float alpha = map(i, 0, estela.size(), 0, 200);
    stroke(0, 255, 200, alpha);
    strokeWeight(map(i, 0, estela.size(), 1, 8));
    line(p1.x, p1.y, p2.x, p2.y);
  }
}

/*
 * 4. DIBUJO INTERVENIDO CON PARTICULAS
 */
void dibujarMemoria(ArrayList<Contour> contours) {
  push();
  stroke(255, 0, 0);
  translate(0, 480);
  fill(191, 228, 183);
  rect(0, 0, width/2, 480);
  
  
  // Dibujar particulas
   for (Particle pp : particulas) {
      pp.run();
      stroke(0, 0, 0);
      strokeWeight(2);
      fill(0, 255, 0);
      pp.display();
   }    
    
    
  // Generar particulas
  for (int i= 0; i < contours.size(); i++) {
    
    fill(255, 255, 0);
    if (frameCount % 100 == 0) {
      for (PVector point : contours.get(i).getPolygonApproximation().getPoints()) {
        PVector pos = new PVector(point.x, point.y);
        particulas.add(new Particle(pos));
        particulas2.add(new Particle(pos));
      }   
    }
    
    
    // Dibujar Formas
    beginShape();
    stroke(255, 0, 0);
    for (PVector point : contours.get(i).getPolygonApproximation().getPoints()) {
      vertex(point.x, point.y);
    }
    endShape();   
    
  
  }

    
  // Dibujar particulas 2
   for (Particle pp : particulas2) {
      pp.run();
      stroke(255, 255, 0);
      strokeWeight(2);
      fill(0, 0, 255);
      pp.display();
    }
    
  pop();
  
}



/*
 * 5. DIBUJO TECNO
 */
void dibujarTecno(ArrayList<Contour> contours) {
    push();
    stroke(100, 120, 120);
    translate(960, 480);
    fill(207, 213, 210);
    rect(0, 0, 1280, 480);
    strokeWeight(1);
    for (int i= 0; i < contours.size(); i++) {
      for (PVector point : contours.get(i).getPolygonApproximation().getPoints()) {
         float x = random(0, 1280);
         line(x < 720 ? 0 : 1280, random(0, 480), point.x, point.y);
         rect(point.x, point.y, 30, 22);
         push();
         fill(0);
         textFont(fuente);
         text("A" + random(1, 300),point.x, point.y);
         pop();
      }
    }
    pop();
}
