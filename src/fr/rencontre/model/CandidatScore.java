package fr.rencontre.model;

/** Candidat avec score, distance et correspondance de genre. */
public class CandidatScore {

    private final User user;
    private final int scorePourcent;
    private final double distanceKm;
    private final boolean genreCorrespond;

    public CandidatScore(User user, int scorePourcent, double distanceKm, boolean genreCorrespond) {
        this.user = user;
        this.scorePourcent = scorePourcent;
        this.distanceKm = distanceKm;
        this.genreCorrespond = genreCorrespond;
    }

    public User getUser() { return user; }
    public int getScorePourcent() { return scorePourcent; }
    public double getDistanceKm() { return distanceKm; }
    public boolean isGenreCorrespond() { return genreCorrespond; }
}
