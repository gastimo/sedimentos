// A simple Particle class

class Particle {
  PVector position;
  PVector velocity;
  PVector acceleration;
  float lifespan;
  String texto = null;

  Particle(PVector l) {
    acceleration = new PVector(random(-0.02, 0.02), random(-0.09, 0.09));
    velocity = new PVector(random(-2, 2), random(-2, 2));
    position = l.copy();
    lifespan = 255.0;
  }

  void run() {
    update();
    display();
  }
  
  void setTexto(String texto) {
    texto = texto;
  }

  // Method to update position
  void update() {
    if (texto == null) {
      velocity.add(acceleration);
      position.add(velocity);
    }
    lifespan -= 1.0;
  }

  // Method to display
  void display() {
    //stroke(255, lifespan);
    //fill(255, lifespan);
    if (!isDead()) {
      if (texto == null) {
        float radio = random(2, 44);
        ellipse(position.x, position.y, radio, radio);
      }
    }
  }
  
  
  void display2() {
    //stroke(255, lifespan);
    //fill(255, lifespan);
    if (!isDead()) {
      if (texto == null) {
        float radio = random(2, 44);
        rect(position.x, position.y, radio, radio);
      }
    }
  }

  // Is the particle still useful?
  boolean isDead() {
    if (lifespan < 0.0) {
      return true;
    } else {
      return false;
    }
  }
}
