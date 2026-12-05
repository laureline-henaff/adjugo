package fr.adjugo.dal;

import fr.adjugo.bo.CCategorie;
import fr.adjugo.bo.CRetrait;

import java.util.List;

public interface RetraitDAO {
    String CreateRetrait(CRetrait Retrait);
    String ModifyRetrait(CRetrait Retrait);
    String DeleteRetrait(int id);
    CRetrait SearchRetrait(int id);
    CRetrait SearchRetraitByArticleID(int id);
}
