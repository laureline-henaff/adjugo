package fr.adjugo.bll.Impl;

import fr.adjugo.bll.CategorieService;
import fr.adjugo.bo.CCategorie;
import fr.adjugo.dal.CategorieDAO;
import fr.adjugo.dal.EnchereDAO;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class CategorieServiceImpl implements CategorieService {

    private CategorieDAO categorieDAO;


    public CategorieServiceImpl(CategorieDAO categorieDAO) {
        this.categorieDAO = categorieDAO;
    }
    @Override
    public String CreateCategorie(CCategorie categorie) {
        return categorieDAO.CreateCategorie(categorie);
    }

    @Override
    public String ModifyCategorie(CCategorie categorie) {
        return categorieDAO.ModifyCategorie(categorie);
    }

    @Override
    public String DeleteCategorie(int id) {
        return categorieDAO.DeleteCategorie(id);
    }

    @Override
    public CCategorie SearchCategorie(int id) {
        return categorieDAO.SearchCategorie(id);
    }

    @Override
    public List<CCategorie> ListCategorie() {
        return categorieDAO.ListCategorie();
    }
}
