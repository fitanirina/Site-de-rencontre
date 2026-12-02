package fr.rencontre.service;

import fr.rencontre.model.CandidatScore;
import fr.rencontre.model.User;
import fr.rencontre.util.GeoUtil;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Algorithme de matching multicriteres.
 */
public class MatchingService {

    private static final double POIDS_AGE = 0.25;
    private static final double POIDS_LIEU = 0.20;
    private static final double POIDS_INTERETS = 0.35;
    private static final double POIDS_PREFS = 0.20;
    private static final double DISTANCE_MAX_KM = 500.0;

    public static final String TRI_SCORE = "score";
    public static final String TRI_DISTANCE = "distance";
    public static final String TRI_GENRE = "genre";

    public double calculerScore(User a, User b) {
        double scoreAge = scoreAge(a, b);
        double scoreLieu = scoreLocalisation(a, b);
        double scoreInterets = scoreInterets(a, b);
        double scorePrefs = scorePreferencesReciproques(a, b);

        if (scorePrefs == 0) {
            return 0;
        }

        double total = POIDS_AGE * scoreAge
                + POIDS_LIEU * scoreLieu
                + POIDS_INTERETS * scoreInterets
                + POIDS_PREFS * scorePrefs;

        return Math.min(1.0, Math.max(0.0, total));
    }

    public int scoreEnPourcentage(User a, User b) {
        return (int) Math.round(calculerScore(a, b) * 100);
    }

    /** Le genre du candidat correspond-il aux preferences de moi ? */
    public boolean genreCorrespond(User moi, User candidat) {
        return correspondAuxPrefs(candidat, moi);
    }

    /**
     * Prepare la liste des candidats avec distance, score et genre.
     */
    public List<CandidatScore> preparerCandidats(User moi, List<User> candidats, int distMaxKm) {
        List<CandidatScore> resultat = new ArrayList<>();
        for (User c : candidats) {
            double km = GeoUtil.distanceKm(moi.getLatitude(), moi.getLongitude(),
                    c.getLatitude(), c.getLongitude());
            if (km <= distMaxKm) {
                int pct = scoreEnPourcentage(moi, c);
                boolean genreOk = genreCorrespond(moi, c);
                resultat.add(new CandidatScore(c, pct, km, genreOk));
            }
        }
        return resultat;
    }

    /** Tri : score, distance ou genre (puis score). */
    public void trier(List<CandidatScore> liste, String modeTri) {
        if (TRI_DISTANCE.equals(modeTri)) {
            liste.sort(Comparator.comparingDouble(CandidatScore::getDistanceKm));
        } else if (TRI_GENRE.equals(modeTri)) {
            liste.sort(Comparator
                    .comparing(CandidatScore::isGenreCorrespond).reversed()
                    .thenComparing(Comparator.comparingInt(CandidatScore::getScorePourcent).reversed()));
        } else {
            liste.sort(Comparator.comparingInt(CandidatScore::getScorePourcent).reversed());
        }
    }

    private double scoreAge(User a, User b) {
        return (scoreAgeUnSens(a, b) + scoreAgeUnSens(b, a)) / 2.0;
    }

    private double scoreAgeUnSens(User candidat, User quiRegarde) {
        int age = candidat.getAge();
        int min = quiRegarde.getAgeMinPref();
        int max = quiRegarde.getAgeMaxPref();
        if (age < min || age > max) {
            return 0;
        }
        int milieu = (min + max) / 2;
        int demiTranche = Math.max(1, (max - min) / 2);
        int ecart = Math.abs(age - milieu);
        return 1.0 - ((double) ecart / demiTranche);
    }

    private double scoreLocalisation(User a, User b) {
        double km = GeoUtil.distanceKm(a.getLatitude(), a.getLongitude(), b.getLatitude(), b.getLongitude());
        if (km >= DISTANCE_MAX_KM) {
            return 0;
        }
        return 1.0 - (km / DISTANCE_MAX_KM);
    }

    private double scoreInterets(User a, User b) {
        double jaccardAB = jaccard(a.getInterestIds(), b.getInterestIds());
        double jaccardPrefs = scoreInteretsSouhaites(a, b);
        return (jaccardAB + jaccardPrefs) / 2.0;
    }

    private double jaccard(List<Integer> setA, List<Integer> setB) {
        if (setA.isEmpty() && setB.isEmpty()) {
            return 0.5;
        }
        Set<Integer> inter = new HashSet<>(setA);
        inter.retainAll(setB);
        Set<Integer> union = new HashSet<>(setA);
        union.addAll(setB);
        if (union.isEmpty()) {
            return 0;
        }
        return (double) inter.size() / union.size();
    }

    private double scoreInteretsSouhaites(User a, User b) {
        double ab = ratioIntersection(a.getInterestIds(), b.getInterestPrefIds());
        double ba = ratioIntersection(b.getInterestIds(), a.getInterestPrefIds());
        return (ab + ba) / 2.0;
    }

    private double ratioIntersection(List<Integer> interets, List<Integer> souhaites) {
        if (souhaites.isEmpty()) {
            return 1.0;
        }
        Set<Integer> inter = new HashSet<>(interets);
        inter.retainAll(souhaites);
        return (double) inter.size() / souhaites.size();
    }

    private double scorePreferencesReciproques(User a, User b) {
        if (!correspondAuxPrefs(a, b) || !correspondAuxPrefs(b, a)) {
            return 0;
        }
        return 1.0;
    }

    private boolean correspondAuxPrefs(User candidat, User quiRegarde) {
        if (!genreAccepte(candidat.getGenre(), quiRegarde.getGenresPref())) {
            return false;
        }
        int age = candidat.getAge();
        return age >= quiRegarde.getAgeMinPref() && age <= quiRegarde.getAgeMaxPref();
    }

    private boolean genreAccepte(String genre, List<String> genresPref) {
        if (genresPref == null || genresPref.isEmpty()) {
            return true;
        }
        for (String g : genresPref) {
            if (g.trim().equalsIgnoreCase(genre)) {
                return true;
            }
        }
        return false;
    }

    public int scoreInteretsCommunsSimple(User a, User b) {
        Set<Integer> communs = new HashSet<>(a.getInterestIds());
        communs.retainAll(b.getInterestIds());
        return communs.size();
    }
}
