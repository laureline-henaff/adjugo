package fr.adjugo.bll.Impl;

import fr.adjugo.bll.UtilisateurService;
import fr.adjugo.bo.CUtilisateur;
import fr.adjugo.dal.UtilisateurDAO;
import fr.adjugo.exceptions.BusinessCode;
import fr.adjugo.exceptions.BusinessException;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class UtilisateurServiceImpl implements UtilisateurService {

    private UtilisateurDAO utilisateursDAO;

    BusinessException be = new BusinessException();


    public UtilisateurServiceImpl(UtilisateurDAO utilisateursDAO) {
        this.utilisateursDAO = utilisateursDAO;
    }
    @Override
    public String Inscription(CUtilisateur utilisateur) {
        return utilisateursDAO.Subscribe(utilisateur);
    }

    @Override
    public CUtilisateur ViewProfil(int id) {
        return utilisateursDAO.ViewProfil(id);
    }

    @Override
    public String DeleteProfil(int id) {
        return utilisateursDAO.DeleteProfil(id);
    }

    @Override
    public String ModifyProfil(CUtilisateur utilisateur) {

           return utilisateursDAO.ModifyProfil(utilisateur);

    }

    @Override
    public String DeleteProfil(CUtilisateur utilisateur) {
        return utilisateursDAO.DeleteProfil(utilisateur);
    }

    @Override
    public String DesactiveProfil(CUtilisateur utilisateur) {
        return utilisateursDAO.DesactiveProfil(utilisateur);
    }

    @Override
    public String DeleteMultiProfil(List<CUtilisateur> utilisateurList) {
        return utilisateursDAO.DeleteMultiProfil(utilisateurList);
    }
    @Override
    public CUtilisateur getUtilisateurByEmail(String mail) {
        return utilisateursDAO.getUtilisateurByEmail(mail);
    }

    @Override
    public boolean checkUser(String mail) {
        return utilisateursDAO.checkUser(mail);
    }

    @Override
    public CUtilisateur viewAcheteurByArticleID(int id) {
        return utilisateursDAO.viewAcheteurByArticleID(id);
    }

    @Override
    public String ModifyRoleUtilisateur(int id, int isAdministrateur) {
        return utilisateursDAO.ModifyRoleUtilisateur(id,isAdministrateur);
    }
    @Override
    public String achatCredits(CUtilisateur utilisateur, int creditsAmount) {
        return utilisateursDAO.achatCredits(utilisateur, creditsAmount);
    }
    @Override
    public List<CUtilisateur> ViewAllUtilisateurs() {
        return utilisateursDAO.ViewAllUtilisateurs();
    }

    @Override
    public String ActiveProfil(CUtilisateur utilisateur) {
        return utilisateursDAO.ActiveProfil(utilisateur);
    }

    @Override
    public boolean verifPassword(String mdp, CUtilisateur utilisateur) {
        return utilisateursDAO.checkPassword(mdp, utilisateur.getNoUtilisateur());
    }
}
