package bibliotheque;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

import javax.persistence.PersistenceException;

import org.hibernate.Session;
import org.hibernate.Transaction;

public class Main {

    public static void main(String[] args) {
        exercice8Crud();
        exercice9Requetes();
        exercice10Declencheurs();
        bonusFraisRetard();
        HibernateUtil.getSessionFactory().close();
    }

    static void exercice8Crud() {
        System.out.println("=== Exercice 8 : CRUD Livre ===");
        Session session = HibernateUtil.getSessionFactory().openSession();
        Transaction tx = session.beginTransaction();

        Livre livre = new Livre();
        livre.setTitre("Le Matou");
        livre.setAuteur("Yves Beauchemin");
        livre.setAnneePublication(1981);
        livre.setIsbn("9780000000999");
        livre.setNbExemplaires(1);
        livre.setNbDisponibles(1);
        session.persist(livre);
        tx.commit();
        System.out.println("1) créé : " + livre);

        Integer id = livre.getIdLivre();
        session.clear();
        Livre relu = session.get(Livre.class, id);
        System.out.println("2) relu : " + relu);

        tx = session.beginTransaction();
        relu.setNbExemplaires(relu.getNbExemplaires() + 1);
        relu.setNbDisponibles(relu.getNbDisponibles() + 1);
        tx.commit();
        System.out.println("3) après ajout d'exemplaire : " + relu);

        tx = session.beginTransaction();
        session.remove(relu);
        tx.commit();

        session.clear();
        Livre apresSuppression = session.get(Livre.class, id);
        System.out.println("4) après suppression : " + apresSuppression);
        session.close();
    }

    static void exercice9Requetes() {
        System.out.println("=== Exercice 9 : HQL ===");
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            List<Emprunt> enCours = session.createQuery(
                    "select e from Emprunt e join fetch e.livre "
                            + "where e.membre.idMembre = :idMembre "
                            + "and e.dateRetourEffective is null "
                            + "order by e.dateRetourPrevue",
                    Emprunt.class)
                    .setParameter("idMembre", 2)
                    .getResultList();
            System.out.println("Emprunts en cours du membre 2 :");
            for (Emprunt e : enCours) {
                System.out.println("  " + e.getLivre().getTitre()
                        + " (retour prévu " + e.getDateRetourPrevue() + ")");
            }

            List<Livre> indisponibles = session.createQuery(
                    "from Livre l where l.nbDisponibles = 0 order by l.titre",
                    Livre.class)
                    .getResultList();
            System.out.println("Livres sans exemplaire disponible :");
            for (Livre l : indisponibles) {
                System.out.println("  " + l.getTitre());
            }
        } finally {
            session.close();
        }
    }

    static void exercice10Declencheurs() {
        System.out.println("=== Exercice 10 : Hibernate et déclencheurs ===");
        Session session = HibernateUtil.getSessionFactory().openSession();
        Transaction tx = session.beginTransaction();
        Livre livre = session.get(Livre.class, 2);
        System.out.println("1) nb_disponibles en mémoire : " + livre.getNbDisponibles());

        Emprunt emprunt = new Emprunt();
        emprunt.setMembre(session.get(Membre.class, 1));
        emprunt.setLivre(livre);
        emprunt.setDateEmprunt(LocalDate.now());
        emprunt.setDateRetourPrevue(LocalDate.now().plusDays(14));
        emprunt.setDateRetourEffective(null);
        session.persist(emprunt);
        tx.commit();

        System.out.println("2) nb_disponibles encore en mémoire : " + livre.getNbDisponibles());
        session.refresh(livre);
        System.out.println("3) nb_disponibles après refresh : " + livre.getNbDisponibles());

        tx = session.beginTransaction();
        try {
            Emprunt refuse = new Emprunt();
            refuse.setMembre(session.get(Membre.class, 1));
            refuse.setLivre(session.get(Livre.class, 5));
            refuse.setDateEmprunt(LocalDate.now());
            refuse.setDateRetourPrevue(LocalDate.now().plusDays(14));
            session.persist(refuse);
            tx.commit();
            System.out.println("L'emprunt du livre 5 a été accepté (inattendu).");
        } catch (PersistenceException ex) {
            if (tx.isActive()) {
                tx.rollback();
            }
            System.out.println("Emprunt du livre 5 refusé : " + messageSql(ex));
        } finally {
            session.close();
        }
    }

    static void bonusFraisRetard() {
        System.out.println("=== Bonus : frais_retard(4) ===");
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            BigDecimal frais = (BigDecimal) session
                    .createNativeQuery("SELECT frais_retard(:id)")
                    .setParameter("id", 4)
                    .getSingleResult();
            System.out.println("frais_retard(4) = " + frais);
        } finally {
            session.close();
        }
    }

    private static String messageSql(Throwable ex) {
        Throwable courant = ex;
        String dernier = ex.getMessage();
        while (courant != null) {
            if (courant.getMessage() != null) {
                dernier = courant.getMessage();
            }
            courant = courant.getCause();
        }
        return dernier;
    }
}
