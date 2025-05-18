#include "pcbi/Database/Repositories/CategoryRepository.h"


CategoryRepository::CategoryRepository(std::shared_ptr<pqxx::connection> conn)
{
    this->conn = conn;
}

std::shared_ptr<Category> CategoryRepository::GetById (int id)
{
    pqxx::nontransaction n (*conn.get());
    pqxx::result c(n.exec ("SELECT " COLUMN_ID ", " COLUMN_NAME ", " COLUMN_CREATED_AT " FROM " TABLE_CATEGORY " WHERE " COLUMN_ID " = " + std::to_string(id)+";"));
    std::shared_ptr<Category> category = nullptr;
    if(c.empty()==false)
    {
        //Query to method
        category = std::make_shared<Category>();
        category->Id = c[0][0].as<int>();
        category->Name = c[0][1].as<std::string>();
        category->Createdat = c[0][2].as<std::string>();
    }
    return category;
}
void CategoryRepository::Insert(Category category)
{
    pqxx::work W(*conn.get());
    W.exec("INSERT INTO " TABLE_CATEGORY "  ( " COLUMN_ID " , " COLUMN_NAME ") VALUES ('" +std::to_string(category.Id) + "' , '" + category.Name + "')");
    W.commit();
    conn->disconnect();
}
void CategoryRepository::DeleteById(int id)
{

    pqxx::work W(*conn.get());
    W.exec("Delete from " TABLE_CATEGORY " Where (" COLUMN_ID "  ='" + std::to_string(id) + "')");
    W.commit();
    conn->disconnect();
}
void CategoryRepository::UpdateById(int id, Category category)
{

    pqxx::work W (*conn);
    W.exec ("UPDATE " TABLE_CATEGORY " set " COLUMN_NAME " ='" + category.Name + "', " COLUMN_CREATED_AT " ='" +
            category.Createdat + "', where (" COLUMN_ID "= '" + std::to_string(id) + "')");
    W.commit();
    conn->disconnect();
}

std::vector<std::shared_ptr<Category>> CategoryRepository::List ()
{

    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<Category>> categoryPtrVect;
    pqxx::result R(n.exec("SELECT " COLUMN_ID ", " COLUMN_NAME ", " COLUMN_CREATED_AT " from " TABLE_CATEGORY ""));
    //Query result tp Model
    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); ++c)
    {
        std::shared_ptr<Category> category = nullptr;
        category = std::make_shared<Category>();
        category->Id = c[0].as<int>();
        category->Name = c[1].as<std::string>();
        category->Createdat = c[2].as<std::string>();
        categoryPtrVect.push_back(category);
    }
    conn->disconnect();
    return categoryPtrVect;
}

// usefule methodes for config
void CategoryRepository::setTheme(int theme){
    pqxx::work W(*conn.get());
    W.exec("update " TABLE_CONFIG " set " COLUMN_THEME " = "+std::to_string(theme));
    W.commit();
    conn->disconnect();
}

int CategoryRepository::getTheme () {
    pqxx::nontransaction n (*conn.get());
    int theme;
    pqxx::result R(n.exec("SELECT " COLUMN_THEME " from " TABLE_CONFIG ));
    if (!R.empty()) {
        theme = R.at(0)[0].as<int>();
    }
    return theme;
}


// usefule methodes for config
void CategoryRepository::setCameraUri(std::string camerauri){
    pqxx::work W(*conn.get());
        W.exec("update " TABLE_CONFIG " set " COLUMN_CAMERAURI " = '" +camerauri + "'");

    // this Query at first watn to insert on certain id on confilict update value of this record
    W.commit();
    conn->disconnect();
}
std::string CategoryRepository::getCameraUri() {
    pqxx::nontransaction n (*conn.get());
    std::string camerauri;
    pqxx::result R(n.exec("SELECT " COLUMN_CAMERAURI " from " TABLE_CONFIG ));
    if (!R.empty()) {
        camerauri = R.at(0)[0].as<std::string>();
    }
    return camerauri;
}
