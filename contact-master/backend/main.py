from fastapi import FastAPI, HTTPException, Depends
from sqlalchemy.orm import Session
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

import models
from database import SessionLocal, engine

# Création des tables
models.Base.metadata.create_all(bind=engine)

app = FastAPI(title="API Gestion de Contacts")

# configurer CORS pour le mobile (obligatoire pour Flutter)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,#zedtha pour chrome
    allow_methods=["*"],
    allow_headers=["*"],
)

# Connexion DB
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# Schéma de validation Pydantic
class PersonCreate(BaseModel):
    nom: str
    prenom: str
    telephone: str

#  Ajouter un contact
@app.post("/personnes")
def add_person(person: PersonCreate, db: Session = Depends(get_db)):
    if not person.nom or not person.prenom or not person.telephone:
        raise HTTPException(status_code=400, detail="Tous les champs sont obligatoires")

    exists = db.query(models.Person)\
               .filter_by(telephone=person.telephone).first()
    if exists:
        raise HTTPException(status_code=400, detail="Téléphone déjà utilisé")

    new_person = models.Person(**person.dict())
    db.add(new_person)
    db.commit()
    db.refresh(new_person)

    return new_person

# Lister tous les contacts
@app.get("/personnes")
def get_persons(db: Session = Depends(get_db)):
    return db.query(models.Person).all()

# Récupérer par ID
@app.get("/personnes/{id}")
def get_person(id: int, db: Session = Depends(get_db)):
    person = db.query(models.Person).filter_by(id=id).first()
    if not person:
        raise HTTPException(status_code=404, detail="Contact non trouvé")
    return person

# Supprimer
@app.delete("/personnes/{id}")
def delete_person(id: int, db: Session = Depends(get_db)):
    person = db.query(models.Person).filter_by(id=id).first()
    if not person:
        raise HTTPException(status_code=404, detail="Contact non trouvé")

    db.delete(person)
    db.commit()
    return {"message": "Contact supprimé"}
