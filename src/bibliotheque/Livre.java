package bibliotheque;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "livre")
public class Livre {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_livre")
    private Integer idLivre;

    @Column(name = "isbn")
    private String isbn;

    @Column(name = "titre")
    private String titre;

    @Column(name = "auteur")
    private String auteur;

    @Column(name = "annee_publication")
    private Integer anneePublication;

    @Column(name = "nb_exemplaires")
    private Integer nbExemplaires;

    @Column(name = "nb_disponibles")
    private Integer nbDisponibles;

    public Livre() {
    }

    public Integer getIdLivre() {
        return idLivre;
    }

    public void setIdLivre(Integer idLivre) {
        this.idLivre = idLivre;
    }

    public String getIsbn() {
        return isbn;
    }

    public void setIsbn(String isbn) {
        this.isbn = isbn;
    }

    public String getTitre() {
        return titre;
    }

    public void setTitre(String titre) {
        this.titre = titre;
    }

    public String getAuteur() {
        return auteur;
    }

    public void setAuteur(String auteur) {
        this.auteur = auteur;
    }

    public Integer getAnneePublication() {
        return anneePublication;
    }

    public void setAnneePublication(Integer anneePublication) {
        this.anneePublication = anneePublication;
    }

    public Integer getNbExemplaires() {
        return nbExemplaires;
    }

    public void setNbExemplaires(Integer nbExemplaires) {
        this.nbExemplaires = nbExemplaires;
    }

    public Integer getNbDisponibles() {
        return nbDisponibles;
    }

    public void setNbDisponibles(Integer nbDisponibles) {
        this.nbDisponibles = nbDisponibles;
    }

    @Override
    public String toString() {
        return "Livre{id=" + idLivre
                + ", isbn=" + isbn
                + ", titre=" + titre
                + ", auteur=" + auteur
                + ", annee=" + anneePublication
                + ", exemplaires=" + nbExemplaires
                + ", disponibles=" + nbDisponibles
                + "}";
    }
}
