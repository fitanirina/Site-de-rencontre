package fr.rencontre.model;

public class Interest {

    private int id;
    private String label;

    public Interest() {
    }

    public Interest(int id, String label) {
        this.id = id;
        this.label = label;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getLabel() { return label; }
    public void setLabel(String label) { this.label = label; }

    /** Affichage lisible : jeux_video -> Jeux vidéo */
    public String getLabelAffiche() {
        if (label == null) return "";
        return switch (label) {
            case "cinema" -> "Cinéma";
            case "sport" -> "Sport";
            case "musique" -> "Musique";
            case "voyage" -> "Voyage";
            case "cuisine" -> "Cuisine";
            case "lecture" -> "Lecture";
            case "jeux_video" -> "Jeux vidéo";
            case "art" -> "Art";
            case "nature" -> "Nature";
            case "technologie" -> "Technologie";
            case "danse" -> "Danse";
            case "plage" -> "Plage";
            default -> label;
        };
    }
}
