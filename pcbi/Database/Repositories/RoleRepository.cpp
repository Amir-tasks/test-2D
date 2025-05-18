#include "pcbi/Database/Repositories/RoleRepository.h"
#include <QDebug>

RoleRepository::RoleRepository (std::shared_ptr<pqxx::connection> conn){
    this->conn = conn;
}

std::shared_ptr<Role> FillSptr (int id, std::string name, int access, std::shared_ptr<Role> role){
    role = std::make_shared<Role>();
    //fill model
    role->Id = id;
    role->Name = name;
    role->Access = access;
    return role;
}

std::shared_ptr<Role> RoleRepository::GetById (int id){
    pqxx::nontransaction n (*conn.get());
    pqxx::result r (n.exec ("SELECT " COLUMN_ID ", " COLUMN_NAME ", " COLUMN_ACCESS " FROM " TABLE_ROLE " WHERE Id=" + std::to_string(id)));
    std::shared_ptr<Role> role = nullptr;
    //Check to avoid null to int or string erore
    if  (r.empty() ==false){
        role = std::make_shared<Role>();
        role =FillSptr (r[0][0].as<int>(), r[0][1].as<std::string>(), r[0][2].as<int>(), role);
        return role;
    }
    conn->disconnect();
    return role;
}
void RoleRepository::Insert (Role role){
    pqxx::work W(*conn.get());
    W.exec("INSERT INTO " TABLE_ROLE "(" COLUMN_NAME "," COLUMN_ACCESS  ") VALUES ('" +role.Name + "'," + std::to_string(role.Access) + ");");
    W.commit();
    conn->disconnect();
}
void RoleRepository::DeleteById (int id){
    pqxx::work W(*conn.get());
    W.exec("Delete from " TABLE_ROLE "  Where (" COLUMN_ID " ='" +std::to_string(id) + "' );");
    W.commit();
    conn->disconnect();
}
void RoleRepository::UpdateById (int id, Role role){
    pqxx::work W (*conn.get());
    W.exec("UPDATE " TABLE_ROLE " set " COLUMN_NAME " ='" +role.Name + "', " COLUMN_ACCESS " = '" +
           std::to_string(role.Access) + "'  where " COLUMN_ID " = '" + std::to_string(id) + "'");
    W.commit();
    conn->disconnect();
}

std::vector<std::shared_ptr<Role>> RoleRepository::List(){

    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<Role>> RolePtrVect;
    pqxx::result R(n.exec("SELECT " COLUMN_ID "," COLUMN_NAME "," COLUMN_ACCESS " from " TABLE_ROLE ));
    //Query Result to model
    for (pqxx::result::const_iterator r = R.begin(); r != R.end(); ++r){
        std::shared_ptr<Role> role = nullptr;
        role =FillSptr(r[0].as<int>(), r[1].as<std::string>(), r[2].as<int>(), role);
        RolePtrVect.push_back(role);
    }
    conn->disconnect();
    return RolePtrVect;
}

int RoleRepository::getOffset(int limit , int page_id){
    return(page_id - 1) * limit ;
}

std::vector<std::shared_ptr<Role>> RoleRepository::GetPage(int page_id){
    std::vector<std::shared_ptr<Role>> RoleVect;
    pqxx::nontransaction n(*conn.get());
    int limit = 10;
    pqxx::result R(n.exec("SELECT " COLUMN_ID "," COLUMN_NAME "," COLUMN_ACCESS  " FROM " TABLE_ROLE " order by " COLUMN_ID
                          " desc offset "+ std::to_string(getOffset(limit, page_id)) + " limit " + std::to_string(limit)+ ""));
    //Query Result to model
    for (pqxx::result::const_iterator r = R.begin(); r != R.end(); r++)
    {
        std::shared_ptr<Role> role = nullptr;
        role = std::make_shared<Role>();
        role =FillSptr (r[0].as<int>(),  r[1].as<std::string>(), r[2].as<int>(), role);
        RoleVect.push_back(role);
    }
    conn->disconnect();
    return RoleVect;
}

int RoleRepository::RetunRecordCount(){
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*)  from " TABLE_ROLE " ");
    RecordCount  = R.begin()[0].as<int>();
    conn->disconnect();
    return RecordCount;
}

int RoleRepository::InsertValidation (std::string name, int access){
    std::string roleExists ;//Query returning Depend On psql bool saving
    pqxx::nontransaction n (*conn.get());
    pqxx::result R = n.exec("Select exists (Select " COLUMN_NAME  " from  " TABLE_ROLE " where " COLUMN_NAME " = '"+name+"');");
     roleExists = R.begin()[0].as<std::string>();
     conn->disconnect();
    if (roleExists == "t") return -1;
    return 0;
}

int  RoleRepository::UpdateValidation(std::string name, int access , int id ){
    std::string roleExists ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R = n.exec("Select exists (Select " COLUMN_NAME  " from  " TABLE_ROLE " where " COLUMN_NAME " = '"+name+"' and "
                            COLUMN_ID "!='" +std::to_string(id)+ "');");
     roleExists = R.begin()[0].as<std::string>();
     conn->disconnect();
    if (roleExists == "t") return -1;
    return 0;
}
