package fr.rencontre.model;

import java.util.ArrayList;
import java.util.List;

public class User {

    private int id;
    private String email;
    private String motDePasse;
    private String nom;
    private int age;
    private String genre;
    private String ville;
    private String codePostal;
    private double latitude;
    private double longitude;
    private String contact = "";
    private String bio = "";
    private List<String> genresPref = new ArrayList<>();
    private int ageMinPref;
    private int ageMaxPref;
    private boolean profilComplete;
    private List<Integer> interestIds = new ArrayList<>();
    private List<Integer> interestPrefIds = new ArrayList<>();
    private List<String> interestLabels = new ArrayList<>();

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getMotDePasse() { return motDePasse; }
    public void setMotDePasse(String motDePasse) { this.motDePasse = motDePasse; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public int getAge() { return age; }
    public void setAge(int age) { this.age = age; }

    public String getGenre() { return genre; }
    public void setGenre(String genre) { this.genre = genre; }

    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }

    public String getCodePostal() { return codePostal; }
    public void setCodePostal(String codePostal) { this.codePostal = codePostal; }

    public double getLatitude() { return latitude; }
    public void setLatitude(double latitude) { this.latitude = latitude; }

    public double getLongitude() { return longitude; }
    public void setLongitude(double longitude) { this.longitude = longitude; }

    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }

    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }

    public List<String> getGenresPref() { return genresPref; }
    public void setGenresPref(List<String> genresPref) { this.genresPref = genresPref; }

    public int getAgeMinPref() { return ageMinPref; }
    public void setAgeMinPref(int ageMinPref) { this.ageMinPref = ageMinPref; }

    public int getAgeMaxPref() { return ageMaxPref; }
    public void setAgeMaxPref(int ageMaxPref) { this.ageMaxPref = ageMaxPref; }

    public boolean isProfilComplete() { return profilComplete; }
    public void setProfilComplete(boolean profilComplete) { this.profilComplete = profilComplete; }

    public List<Integer> getInterestIds() { return interestIds; }
    public void setInterestIds(List<Integer> interestIds) { this.interestIds = interestIds; }

    public List<Integer> getInterestPrefIds() { return interestPrefIds; }
    public void setInterestPrefIds(List<Integer> interestPrefIds) { this.interestPrefIds = interestPrefIds; }

    public List<String> getInterestLabels() { return interestLabels; }
    public void setInterestLabels(List<String> interestLabels) { this.interestLabels = interestLabels; }

    public boolean aUnContact() {
        return contact != null && !contact.trim().isEmpty();
    }
}
