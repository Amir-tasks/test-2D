#include "pcbi/Database/Repositories/CustomerRepository.h"


CustomerRepository::CustomerRepository(std::shared_ptr<pqxx::connection> conn)
{
    this->conn = conn;
}

std::shared_ptr<Customer> CustomerRepository::GetById(int id)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result c(n.exec("SELECT " COLUMN_FNAME "," COLUMN_LNAME "," COLUMN_CRATED_AT "," COLUMN_PHONE "," COLUMN_COMPANY_NAME "," COLUMN_ECONOMIC_ID ","
                          COLUMN_CUSTOMERTYPE " FROM " TABLE_CUSTOMER " WHERE " COLUMN_ID "=" + std::to_string(id)));
    std::shared_ptr<Customer> customer = nullptr;
    // this IF for avoid null to string or null to int error
    if (c.empty()==false)
    {
        customer = std::make_shared<Customer>();
        customer->Fname = c[0][0].as<std::string>();
        customer->Lname = c[0][1].as<std::string>();
        customer->Createdat = c[0][2].as<std::string>();
        customer->Phone = c[0][3].as<std::string>();
        customer->CompanyName = c[0][4].as<std::string>();
        customer->EconomicId = c[0][5].as<std::string>();
        customer->CustomerType = c[0][6].as<int>();
    }
    return customer;
}
void CustomerRepository::Insert(Customer customer)
{
    pqxx::work W(*conn.get());
    W.exec("INSERT INTO " TABLE_CUSTOMER "(" COLUMN_COMPANY_NAME "," COLUMN_PHONE "," COLUMN_EMAIL "," COLUMN_ECONOMIC_ID "," COLUMN_FNAME "," COLUMN_LNAME ","
           COLUMN_CUSTOMERTYPE ") VALUES ('" +customer.CompanyName + "','" + customer.Phone + "','" + customer.Email + "','" + customer.EconomicId + "','" +
           customer.Fname + "','" +customer.Lname + "',"+std::to_string(customer.CustomerType)+")");
    W.commit();
    conn->disconnect();
}
void CustomerRepository::DeleteById(int id)
{
    pqxx::work W(*conn.get());

    W.exec("Delete from \"customer\" Where (Id ='" + std::to_string(id) + "')");
    W.commit();
    conn->disconnect();
}
void CustomerRepository::UpdateById(int id, Customer customer)
{
    pqxx::work W(*conn.get());
    W.exec("UPDATE " TABLE_CUSTOMER " set " COLUMN_COMPANY_NAME " ='" + customer.CompanyName + "', " COLUMN_ECONOMIC_ID "='" + customer.EconomicId + "' ," COLUMN_PHONE " = '" +
           customer.Phone + "'," COLUMN_EMAIL " = '" + customer.Email + "' ," COLUMN_FNAME " = '" + customer.Fname + "'," COLUMN_LNAME "= '" + customer.Lname + "' , " COLUMN_CUSTOMERTYPE " = "+
           std::to_string(customer.CustomerType)+"  where  " COLUMN_ID " = " + std::to_string(id) + "");
    W.commit();
    conn->disconnect();
}

std::vector<std::shared_ptr<Customer>> CustomerRepository::List()
{
    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<Customer>> customerPtrVect;

    pqxx::result R(n.exec("Select " COLUMN_FNAME "," COLUMN_LNAME "," COLUMN_CRATED_AT "," COLUMN_PHONE "," COLUMN_COMPANY_NAME "," COLUMN_ECONOMIC_ID "," COLUMN_ID
                                                ", " COLUMN_CUSTOMERTYPE " from " TABLE_CUSTOMER " order by " COLUMN_ID " desc"));
    // Query result to model
    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); ++c)
    {
        std::shared_ptr<Customer> customer = nullptr;
        customer = std::make_shared<Customer>();
        customer->Fname = c[0].as<std::string>();
        customer->Lname = c[1].as<std::string>();
        customer->Createdat = c[2].as<std::string>();
        customer->Phone = c[3].as<std::string>();
        customer->CompanyName = c[4].as<std::string>();
        customer->EconomicId = c[5].as<std::string>();
        customer->Id = c[6].as<int>();
        customer->CustomerType = c[7].as<int>();
        customerPtrVect.push_back(customer);
    }
    conn->disconnect();
    return customerPtrVect;
}

std::vector<std::shared_ptr<Customer>> CustomerRepository::GetPage(int Page_id)
{
    std::vector<std::shared_ptr<Customer>> CustomerVect;
    pqxx::nontransaction n(*conn.get());
    // offset +1 = first Id that will showed on page
    int offset = 0;
    int limit = 10;
    // get offset from page Id
    offset = (Page_id - 1) * limit;

    pqxx::result R(n.exec("select " COLUMN_ID "," COLUMN_FNAME "," COLUMN_LNAME "," COLUMN_CRATED_AT "," COLUMN_PHONE "," COLUMN_EMAIL "," COLUMN_COMPANY_NAME " ," COLUMN_ECONOMIC_ID
                                        "," COLUMN_CUSTOMERTYPE " from " TABLE_CUSTOMER " order by " COLUMN_ID " desc offset " +std::to_string(offset) + " limit " + std::to_string(limit) + ""));
    //Query Result to model
    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); ++c)
    {
        std::shared_ptr<Customer> customer = nullptr;
        customer = std::make_shared<Customer>();
        customer->Id = c[0].as<std::int32_t>();
        customer->Fname = c[1].as<std::string>();
        customer->Lname = c[2].as<std::string>();
        customer->Createdat = c[3].as<std::string>();
        customer->Phone = c[4].as<std::string>();
        customer->Email = c[5].as<std::string>();
        customer->CompanyName = c[6].as<std::string>();
        customer->EconomicId = c[7].as<std::string>();
        customer->CustomerType = c[8].as<std::int32_t>();

        CustomerVect.push_back(customer);
    }
    conn->disconnect();
    return CustomerVect;
}
int CustomerRepository::RetunRecordCount(){
    int RecordCount =0;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*) from " TABLE_CUSTOMER "");
    if (R.empty()== false){
        RecordCount  = R[0][0].as<int>();
    }
    return RecordCount;
}
int CustomerRepository::UpdateValidation(std::string fname, std::string lname, std::string email, std::string phone,
                                                                   std::string company_name, std::string economicId,  int customertype, int id){
    bool validation ;
    std::string customerVality ;
    std::string message;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R ;
    if (customertype ==2 )
        R = n.exec("Select exists (Select " COLUMN_COMPANY_NAME " from " TABLE_CUSTOMER " where " COLUMN_COMPANY_NAME " = '"+
                   company_name+"' and " COLUMN_ECONOMIC_ID " = '" + economicId + "' and " COLUMN_ID " <> "+std::to_string(id)+");");
    else
        R = n.exec("Select exists (Select " COLUMN_FNAME "," COLUMN_LNAME " from " TABLE_CUSTOMER
                                                       " where " COLUMN_FNAME " = '"+fname +"' and " COLUMN_LNAME " ='"+lname+"'and  " COLUMN_ID " <> "+std::to_string(id)+");");
    customerVality = R.begin()[0].as<std::string>();
    conn->disconnect();
    if (customerVality == "t")
                return -1;
    return 0;
}
std::vector<std::shared_ptr<Customer>> CustomerRepository::GetSearchedCustomerNameWithId(std::string instance)
{
    std::vector<std::shared_ptr<Customer>> CustomerVect;
    pqxx::nontransaction n(*conn.get());

    pqxx::result R(n.exec(" select " COLUMN_ID " ,"
                                               " " COLUMN_FNAME ", "
                                                                "" COLUMN_LNAME" ,"
                                                                               "" COLUMN_COMPANY_NAME " ,"
                                                                                                      " " COLUMN_CUSTOMERTYPE ""
                                                                                                                              " from " TABLE_CUSTOMER " "
                                                                                                                                                      " where (" COLUMN_COMPANY_NAME "::VARCHAR(50)LIKE '%"+
                          instance+"%') or (" COLUMN_LNAME "::VARCHAR(50)LIKE '%"+instance
                          +"%') or (" COLUMN_FNAME "::VARCHAR(50)LIKE '%"+instance+"%');"));
    // Query result to model
    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); ++c)
    {
        std::shared_ptr<Customer> customer = nullptr;
        customer = std::make_shared<Customer>();
        customer->Id = c[0].as<std::int32_t>();
        customer->Fname = c[1].as<std::string>();
        customer->Lname = c[2].as<std::string>();
        customer->CompanyName = c[3].as<std::string>();
        customer->CustomerType = c[4].as<int>();
        CustomerVect.push_back(customer);
    }
    conn->disconnect();
    return CustomerVect;
}

int CustomerRepository::InsertValidation (std::string fname, std::string lname, std::string email, std::string phone ,
                                                                    std::string company_name ,std::string economicId,  int customerType) {
    std::string customerVality ;
    std::string message;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R ;
    if (customerType ==2 )
        R = n.exec("Select exists (Select " COLUMN_COMPANY_NAME "  from " TABLE_CUSTOMER " where " COLUMN_COMPANY_NAME "  = '"+company_name+"' "
                                                                   "and " COLUMN_ECONOMIC_ID " = '" + economicId + "')");
    else if (customerType==1)
        R = n.exec("Select exists (Select " COLUMN_FNAME ","
                                                         " " COLUMN_LNAME " from " TABLE_CUSTOMER
                                                         " where " COLUMN_FNAME "  = '"+fname+"' and " COLUMN_LNAME "='"+lname+"')");
//    for (auto i = R.begin(); i != R.end(); i ++ ){
//        customerVality = i[0].as<std::string>();
//    }
    customerVality = R.begin()[0].as<std::string>();
    conn->disconnect();

    if (customerVality == "t")
                return -1;
    return 0;
}
