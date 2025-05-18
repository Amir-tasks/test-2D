#ifndef ROLE_REPOSITORY_HPP
#define ROLE_REPOSITORY_HPP

#include <pqxx/pqxx>
#include <stdlib.h>
#include <iostream>
#include <string>
#include <shared_mutex>
#include <memory>
#include <list>
#include <utility>
#include <regex>



#define TABLE_ROLE "public.role"
#define COLUMN_ID "id"
#define COLUMN_NAME "name"
#define COLUMN_ACCESS "access"
//model
//enum RoleEnum {admin=1 , Operator=2 , imageOperator=3};

struct Role
{
    int Id;
    std::string Name;
    int Access;
};

class RoleRepository
{

private:
    std::shared_ptr<pqxx::connection> conn;
    int getOffset(int limit , int page_id);

public:
    //Crud Methods
    std::vector<std::shared_ptr<Role>> List ();
    void Insert (Role role);
    void DeleteById (int id);
    void UpdateById (int id, Role role);
    //connection
    RoleRepository (std::shared_ptr<pqxx::connection> conn);
    std::shared_ptr<Role> GetById (int id);
    // get page
    std::vector<std::shared_ptr<Role>> GetPage (int page_id);
    //Retun Record Count
    int  RetunRecordCount ();
    //validations
    int InsertValidation (std::string name, int access);
    int UpdateValidation (std::string name, int access, int id);
    bool DeleteValidation (int id);
};

#endif
