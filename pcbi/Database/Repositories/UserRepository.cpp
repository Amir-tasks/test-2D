#include "pcbi/Database/Repositories/UserRepository.h"
#include <QDebug>

UserRepository::UserRepository (std::shared_ptr<pqxx::connection> conn)
{
    this->conn = conn;
}

std::shared_ptr<User> FillSptr (int id, std::string fname, std::string lname, std::string username, std::string password, int roleid,
                                std::string createdAt,std::shared_ptr<User> user) {
    user = std::make_shared<User>();
    //fill model
    user->Id = id;
    user->Fname = fname;
    user->Lname = lname;
    user->Username = username;
    user->Password = password;
    user->Roleid = roleid;
    user->Createdtime = createdAt;
    return user;
}
std::shared_ptr<User> UserRepository::GetById (int id)
{
    pqxx::nontransaction n (*conn.get());
    pqxx::result u (n.exec ("SELECT " COLUMN_ID ", " COLUMN_FNAME ", " COLUMN_LNAME ", " COLUMN_CODEMELLI ","
                                                                                                          "" COLUMN_PHONE " , " COLUMN_USERNAME ", " COLUMN_PASSWORD ", "
                                                                                                                                                                     "" COLUMN_ROLE ","
                                                                                                                                                                                    "  "  COLUMN_CRATED_AT ""
                                                                                                                                                                                                           " FROM " TABLE_USER ""
                                                                                                                                                                                                                               " WHERE Id=" +
                            std::to_string(id)));
    std::shared_ptr<User> user = nullptr;
    //Check to avoid null to int or string erore
    if  (u.empty() ==false)
    {
        user = std::make_shared<User>();
        user =FillSptr (u[0][0].as<int>(), u[0][1].as<std::string>(), u[0][2].as<std::string>(), u[0][5].as<std::string>(),
                u[0][6].as<std::string>(), u[0][7].as<int>(), u[0][8].as<std::string>(), user);
        return user;
    }
    conn->disconnect();
    return user;
}
void UserRepository::Insert (User user)
{
    //The Role May defien later
    //    user.Role = 1;
    pqxx::work W(*conn.get());
    W.exec("INSERT INTO " TABLE_USER "  (" COLUMN_FNAME " , " COLUMN_LNAME " ," COLUMN_PHONE ", " COLUMN_USERNAME ""
                                                                                                                  ", " COLUMN_PASSWORD ", " COLUMN_ROLE ") VALUES ('" +user.Fname + "', '"
           + user.Lname + "', '" + user.Phone + "','" + user.Username + "', '" + user.Password + "', '" + std::to_string(user.Roleid) + "');");
    W.commit();
    conn->disconnect();
}
void UserRepository::DeleteById (int id)
{
    pqxx::work W(*conn.get());
    W.exec("Delete from " TABLE_USER "  Where (" COLUMN_ID " ='" +std::to_string(id) + "' );");
    W.commit();
    conn->disconnect();
}

int UserRepository::GetUserCountByRole(int id){
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*) from " TABLE_USER " where " COLUMN_ROLE " = "+std::to_string(id)+"");
    for(auto i = R.begin(); i != R.end(); i++){
        RecordCount  = i[0].as<int>();
    }
    conn->disconnect();
    return RecordCount;
}

void UserRepository::UpdateById (int id, User user)
{
    pqxx::work W (*conn.get());
    W.exec("UPDATE " TABLE_USER " set " COLUMN_FNAME " ='" +user.Fname + "', " COLUMN_LNAME " = '" +
           user.Lname + "', " COLUMN_CODEMELLI " = '"+ user.CodeMelli + "' , " COLUMN_PHONE " = '" + user.Phone
           + "', " COLUMN_USERNAME " = '" + user.Username + "', " COLUMN_PASSWORD " ='" + user.Password +
           "', " COLUMN_ROLE " ='" + std::to_string(user.Roleid) + "'  where " COLUMN_ID " = '" + std::to_string(id) + "'");
    W.commit();
    conn->disconnect();
}

std::vector<std::shared_ptr<User>> UserRepository::List()
{

    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<User>> UserPtrVect;
    pqxx::result R(n.exec("SELECT " COLUMN_ID "," COLUMN_FNAME ","
                                                                COLUMN_LNAME "," COLUMN_CODEMELLI "," COLUMN_PHONE "," COLUMN_USERNAME "," COLUMN_PASSWORD "," COLUMN_ROLE "," COLUMN_CRATED_AT " from " TABLE_USER ));
    //Query Result to model
    for (pqxx::result::const_iterator u = R.begin(); u != R.end(); ++u)
    {
        std::shared_ptr<User> user = nullptr;
        user =FillSptr(u[0].as<int>(), u[1].as<std::string>(), u[2].as<std::string>(), u[5].as<std::string>(),
                u[6].as<std::string>(), u[7].as<int>(), u[8].as<std::string>(), user);
        UserPtrVect.push_back(user);
    }
    conn->disconnect();
    return UserPtrVect;
}

// This Method get userId for login
int UserRepository::findUserId (std::string username, std::string password) {
    int id = 0;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R (n.exec ("Select " COLUMN_PASSWORD " , " COLUMN_ID "  from " TABLE_USER " "
                                                                                           " where " COLUMN_USERNAME " = '"+username+"'"));
    if (!R.empty()){
        if( password ==R[0][0].as<std::string>())
            id =R [0][1].as<int>();
    }
    return id ;
}

int UserRepository::getOffset(int limit , int page_id){
    return(page_id - 1) * limit ;
}

std::vector<std::shared_ptr<User>> UserRepository::GetPage(int page_id)
{
    std::vector<std::shared_ptr<User>> UserVect;
    pqxx::nontransaction n(*conn.get());
    int limit = 10;
    pqxx::result R(n.exec("SELECT u." COLUMN_ID ",u." COLUMN_FNAME ",u." COLUMN_LNAME ",u." COLUMN_CODEMELLI ",u." COLUMN_PHONE ",u." COLUMN_USERNAME
                  ",u." COLUMN_PASSWORD ",u." COLUMN_ROLE ",r." COLUMN_ROLE_NAME ",u." COLUMN_CRATED_AT " FROM " TABLE_USER " as u inner join "
                  TABLE_ROLE " as r on u." COLUMN_ROLE " = r." COLUMN_ID " order by u." COLUMN_ID " desc offset "+ std::to_string(getOffset(limit, page_id)) + " limit " + std::to_string(limit)+ ""));
    //Query Result to model
    for (pqxx::result::const_iterator u = R.begin(); u != R.end(); u++)
    {
        std::shared_ptr<User> user = nullptr;
        user = std::make_shared<User>();
        user =FillSptr (u[0].as<int>(),  u[1].as<std::string>(), u[2].as<std::string>(), u[5].as<std::string>(),
                u[6].as<std::string>(), u[7].as<int>(), u[9].as<std::string>(), user);
        user->RoleName=u[8].as<std::string>();
        UserVect.push_back(user);
    }
    conn->disconnect();
    return UserVect;
}

int UserRepository::RetunRecordCount() {
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*)  from " TABLE_USER " ");
    RecordCount  = R.begin()[0].as<int>();
    conn->disconnect();
    return RecordCount;
}

int UserRepository::InsertValidation (std::string fname, std::string lname, std::string phone,
                                                                std::string Username, std::string Password) {
    std::string userExists ;//Query returning Depend On psql bool saving
    pqxx::nontransaction n (*conn.get());
    pqxx::result R = n.exec("Select exists (Select " COLUMN_USERNAME  " from  " TABLE_USER " "
                                                                                           " where " COLUMN_USERNAME " = '"+Username+"');");
     userExists = R.begin()[0].as<std::string>();
     conn->disconnect();
    if (userExists == "t") return -1;
    return 0;
}

int  UserRepository::UpdateValidation(std::string fname, std::string lname, std::string phone,
                                                                std::string username, std::string password , int id ){
    std::string userExists ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R = n.exec("Select exists (Select " COLUMN_USERNAME  " from  " TABLE_USER " where " COLUMN_USERNAME " = '"+username+"' and "
                            COLUMN_ID "!='" +std::to_string(id)+ "');");
     userExists = R.begin()[0].as<std::string>();
     conn->disconnect();
    if (userExists == "t") return -1;
    return 0;
}

//----------------------------------- login new method

std::pair<int , int> UserRepository::FindUser (std::string username , std::string password){\
    int id = 0;
    int role =0;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R (n.exec ("Select " COLUMN_PASSWORD " , " COLUMN_ID " ," COLUMN_ROLE "  from " TABLE_USER " "
                                                                                                            " where " COLUMN_USERNAME " = '"+username+"'"));
    if (!R.empty()){
        if( password ==R[0][0].as<std::string>()){
            id =R [0][1].as<int>();
            role = R[0][2].as<int>();
        }
    }
    return std::pair(id , role);

}




std::shared_ptr<User> UserRepository::findUserByUsername (std::string username , std::string password){
    pqxx::nontransaction n (*conn.get());
    pqxx::result u (n.exec ("SELECT " COLUMN_ID "," COLUMN_FNAME "," COLUMN_LNAME
                                                                                     "," COLUMN_USERNAME "," COLUMN_PASSWORD
                                                                                                "," COLUMN_ROLE " FROM " TABLE_USER " WHERE " COLUMN_USERNAME "='"+username+"'" ));
    std::shared_ptr<User> user = nullptr;
    user = std::make_shared<User>();
    user->Id = 0;
    if  (u.empty() ==false)

        if (password == u[0][4].as<std::string>())
        {
            user->Id = u[0][0].as<int>();
            user->Fname = u[0][1].as<std::string>();
            user->Lname = u[0][2].as<std::string>();
            user->Username = u[0][3].as<std::string>();;
            user->Roleid = u[0][5].as<int>();
//            switch (user->Role) {
//            case 1 : user->role = RoleEnum::admin; break;
//            case 2 : user->role = RoleEnum::Operator; break;
//            case 3 : user->role = RoleEnum::imageOperator; break;
//            }
        }
    conn->disconnect();
    return user;
}
