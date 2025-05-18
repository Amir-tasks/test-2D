#include "pcbi/Database/Repositories/ProjectRepository.h"

ProjectRepository::ProjectRepository(std::shared_ptr<pqxx::connection> conn)
{
    this->conn = conn;
}

std::shared_ptr<Project> ProjectRepository::GetById(int id)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_CREATOR_ID ", " COLUMN_CUSTOMER_ID ", " COLUMN_NAME ", " COLUMN_CREATED_AT
                          " FROM " TABLE_PROJECT " WHERE " COLUMN_ID_PROJECT "=" + std::to_string(id)+""));

    std::shared_ptr<Project> project = nullptr;
    project = std::make_shared<Project>();
    //Query result to model
    if (p.empty()==false)
    {
        project->Creator_id = p[0][0].as<int>();
        project->Customer_id = p[0][1].as<int>();
        project->Name = p[0][2].as<std::string>();
        project->CreatedAt = p[0][3].as<std::string>();
    }
    return project;
}
std::shared_ptr<ProjectImage> ProjectRepository::GetImageById(int id)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result r(n.exec("SELECT " COLUMN_ID "," COLUMN_PROJECT_ID "," COLUMN_EXPOSURE "," COLUMN_GAMMA "," COLUMN_CURRENT "," COLUMN_ORDERX "," COLUMN_ORDERY","
                          COLUMN_VOLTAGE "," COLUMN_FILENAME "," COLUMN_CREATED_AT "," COLUMN_IS_EDIT "," COLUMN_LABEL "," COLUMN_NOFPARTS "," COLUMN_NOFROWS ","
                          COLUMN_NOFCOLS " FROM " TABLE_PROJECT_IMAGE " WHERE " COLUMN_ID " = " + std::to_string(id)+""));
    std::shared_ptr<ProjectImage> projectImage = nullptr;
    //query result to model
    for (pqxx::result::const_iterator c = r.begin(); c != r.end(); c++)
    {
        projectImage = std::make_shared<ProjectImage>();

        projectImage->Id = c[0].as<int>();
        projectImage->ProjectId = c[1].as<int>();
        projectImage->Exposure = c[2].as<int>();
        projectImage->Gamma = c[3].as<int>();
        projectImage->Current = c[4].as<int>();
        projectImage->OrderX = c[5].as<int>();
        projectImage->OrderY = c[6].as<int>();
        projectImage->Voltage= c[7].as<int>();
        projectImage->Filename = c[8].as<std::string>();
        projectImage->CreatedAt = c[9].as<std::string>();
        projectImage->Is_edit = c[10].as<bool>();
        projectImage->Label = c[11].as<std::string>();
        projectImage->nofparts= c[12].as<int>();
        projectImage->nofrows= c[13].as<int>();
        projectImage->nofcols= c[14].as<int>();
    }
    return projectImage;
}

std::shared_ptr<ProjectImage> ProjectRepository::GetImageByFilename(std::string filename)
{
    pqxx::nontransaction n(*conn.get());
    pqxx::result r(n.exec("SELECT " COLUMN_ID "," COLUMN_PROJECT_ID "," COLUMN_EXPOSURE "," COLUMN_GAMMA "," COLUMN_CURRENT "," COLUMN_ORDERX "," COLUMN_ORDERY ","
                          COLUMN_VOLTAGE "," COLUMN_FILENAME "," COLUMN_CREATED_AT "," COLUMN_IS_EDIT "," COLUMN_LABEL "," COLUMN_NOFPARTS "," COLUMN_NOFROWS ","
                          COLUMN_NOFCOLS " FROM " TABLE_PROJECT_IMAGE " WHERE " COLUMN_FILENAME " = '" + filename + "'"));
    std::shared_ptr<ProjectImage> projectImage = nullptr;
    //query result to model
    for (pqxx::result::const_iterator c = r.begin(); c != r.end(); c++)
    {
        projectImage = std::make_shared<ProjectImage>();

        projectImage->Id = c[0].as<int>();
        projectImage->ProjectId = c[1].as<int>();
        projectImage->Exposure = c[2].as<int>();
        projectImage->Gamma = c[3].as<int>();
        projectImage->Current = c[4].as<int>();
        projectImage->OrderX = c[5].as<int>();
        projectImage->OrderY = c[6].as<int>();
        projectImage->Voltage= c[7].as<int>();
        projectImage->Filename = c[8].as<std::string>();
        projectImage->CreatedAt = c[9].as<std::string>();
        projectImage->Is_edit = c[10].as<bool>();
        projectImage->Label = c[11].as<std::string>();
        projectImage->nofparts= c[12].as<int>();
        projectImage->nofrows= c[13].as<int>();
        projectImage->nofcols= c[14].as<int>();
    }
    return projectImage;
}

void ProjectRepository::InsertImage(ProjectImage projectImage)
{
    pqxx::work W(*conn.get());
    //    try{
    W.exec("INSERT INTO  " TABLE_PROJECT_IMAGE "(" COLUMN_PROJECT_ID "," COLUMN_EXPOSURE "," COLUMN_GAMMA "," COLUMN_CURRENT "," COLUMN_ORDERX "," COLUMN_ORDERY ","
             COLUMN_FILENAME "," COLUMN_VOLTAGE "," COLUMN_IS_EDIT "," COLUMN_LABEL "," COLUMN_NOFPARTS "," COLUMN_NOFROWS "," COLUMN_NOFCOLS "," COLUMN_OPERATOR_ID") "
                         "VALUES ('" + std::to_string(projectImage.ProjectId) + "','" + std::to_string(projectImage.Exposure) + "', '" +
                         std::to_string(projectImage.Gamma) + "', '" + std::to_string(projectImage.Current) + "', '" + std::to_string(projectImage.OrderX) + "', '" +
                         std::to_string(projectImage.OrderY) + "', '" + projectImage.Filename + "', "+std::to_string(projectImage.Voltage)+", '"+
                         projectImage.Is_edit + "' ,'"+projectImage.Label+"' ,'"+std::to_string(projectImage.nofparts)+"' ,'"+std::to_string(projectImage.nofrows)+"' ,'"+
                         std::to_string(projectImage.nofcols)+"' ,'"+std::to_string(projectImage.operatorid) +"')");
    W.commit();
    conn->disconnect();
    //    }
    //    catch (std::exception ex) {
    //        std::cout << "Database error : ProjectRepository::InsertImage" << std::endl;
    //        }
    //    std::cout << "********************************" << std::endl;

}

void ProjectRepository::DeleteById(int id)
{
    pqxx::work W(*conn.get());

    W.exec("Delete from " TABLE_PROJECT " Where (" COLUMN_ID_PROJECT " ='" + std::to_string(id) + "')");
    W.commit();
    conn->disconnect();
}
void ProjectRepository::DeleteImageById(int id)
{

    pqxx::work W(*conn.get());

    W.exec("Delete from " TABLE_PROJECT_IMAGE "  Where (" COLUMN_ID_PROJECT " ='" +std::to_string(id) + "')");
    W.commit();
    conn->disconnect();
}
void ProjectRepository::UpdateById(int id, Project project)
{

    pqxx::work W(*conn.get());
    W.exec("UPDATE " TABLE_PROJECT " set " COLUMN_CUSTOMER_ID "  ='" + std::to_string(project.Customer_id) + "', " COLUMN_NAME " = '" + project.Name
           + "' where " COLUMN_ID_PROJECT " = '" + std::to_string(id) + "'");
    W.commit();
    conn->disconnect();
}
void ProjectRepository::UpdateImageById(int id, ProjectImage projectImage)
{

    pqxx::work W(*conn.get());
    W.exec("UPDATE " TABLE_PROJECT_IMAGE " set " COLUMN_PROJECT_ID " = '" + std::to_string(projectImage.ProjectId) + "' , " COLUMN_EXPOSURE " = '" +
           std::to_string(projectImage.Exposure) + "', " COLUMN_GAMMA " ='" + std::to_string(projectImage.Gamma) + "' , " COLUMN_CURRENT " = '" +
           std::to_string(projectImage.Current) + "', " COLUMN_ORDERX "= '" + std::to_string(projectImage.OrderX)+ "' ," COLUMN_VOLTAGE "= "+
           std::to_string(projectImage.Voltage)+" , " COLUMN_ORDERY "  = '" + std::to_string(projectImage.OrderY) + "' , " COLUMN_FILENAME "=  '" +
           projectImage.Filename + "',  " COLUMN_IS_EDIT " = 'true',  " COLUMN_LABEL " = '" + projectImage.Label + "'," + COLUMN_NOFPARTS " = '" +
           std::to_string(projectImage.nofparts) + "'," +COLUMN_NOFROWS " = '" + std::to_string(projectImage.nofrows) + "'," +COLUMN_NOFCOLS " = '" +
           std::to_string(projectImage.nofcols) + "' where " COLUMN_ID "  = '"+std::to_string(id)+"' ");
    W.commit();
    conn->disconnect();
}

std::vector<std::shared_ptr<ProjectView>> ProjectRepository::List()
{

    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<ProjectView>> ProjectViewVect;

    //OProject Table we only save ID of user and coustomer and this is not appropriate to show on table so we have tow inner join on custoomet table and user table
    pqxx::result R(n.exec("Select " COLUMN_ID_PROJECT "," COLUMN_NAME " from " TABLE_PROJECT ));

    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); c++){
        std::shared_ptr<ProjectView> project = nullptr;
        project = std::make_shared<ProjectView>();
        project->Id = c[0].as<int>();
        project->Name = c[1].as<std::string>();
        ProjectViewVect.push_back(project);
    }
    conn->disconnect();
    return ProjectViewVect;
}

std::vector<std::shared_ptr<ProjectView>> ProjectRepository::GetPage(int id)
{

    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<ProjectView>> ProjectViewVect;
    int offset = 0;
    int limit = 10;
    //OProject Table we only save ID of user and coustomer and this is not appropriate to show on table so we have tow inner join on custoomet table and user table
    offset = (id - 1) * limit;
    pqxx::result R(n.exec("Select p." COLUMN_ID_PROJECT " ,"
                                " p." COLUMN_NAME " , "
                                 "p." COLUMN_CREATED_AT " ,"
                                " c." COLUMN_CUSTOMERTYPE ", "
                                 "c." COLUMN_COMPANY_NAME ","
                                 "c." COLUMN_FNAME_CUSTOMER  " , "
                                 "c." COLUMN_LNAME_CUSTOMER " ,"
                                " u." COLUMN_FNAME_USER " ,"
                                " u." COLUMN_LNAME_USER " ,"
                               " c."  COLUMN_ID_CUSTOMER "  "
                              " from " TABLE_PROJECT " as p inner join " TABLE_CUSTOMER " as c  on p." COLUMN_CUSTOMER_ID " = c." COLUMN_ID_CUSTOMER
                              " inner join  "  TABLE_USER " as u on p." COLUMN_CREATOR_ID " = u." COLUMN_ID_USER " order by p." COLUMN_ID_PROJECT " desc "
                              "offset " + std::to_string(offset)+ " limit " + std::to_string(limit)+ ""));

    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); c++){
        std::shared_ptr<ProjectView> project = nullptr;
        project = std::make_shared<ProjectView>();
        project->Id = c[0].as<int>();
        project->Name = c[1].as<std::string>();
        project->Createdat = c[2].as<std::string>();

        int customerType = c[3].as<int>();

        // if customer type is haghighi should  fill diffrent value
        if (customerType ==2)
        {
            std::string companyName = c[4].as<std::string>();
            project->CustomerName = companyName;
        }
        if(customerType == 1)
        {
            std::string fname = c[5].as<std::string>();
            std::string lname = c[6].as<std::string>();
            project->CustomerName = fname + " " + lname;
        }


        std::string fname = c[7].as<std::string>();
        std::string lname = c[8].as<std::string>();

        project->CreatorName = fname + " " + lname;
        project->Customer_id = c[9].as<int>();
        ProjectViewVect.push_back(project);
    }
    conn->disconnect();
    return ProjectViewVect;
}
std::vector<std::shared_ptr<Project>> ProjectRepository::GetPageByUserId(int page, int id)
{
    std::vector<std::shared_ptr<Project>> ProjectVect;
    pqxx::nontransaction n(*conn.get());
    int offset = 0;
    int Limit = 10;

    //offset +1 = first id of page
    offset = (id - 1) * Limit;

    pqxx::result R(n.exec("select  " COLUMN_CREATOR_ID ", " COLUMN_CUSTOMER_ID ", " COLUMN_NAME " from " TABLE_PROJECT " where " COLUMN_ID_CUSTOMER " = " + std::to_string(id) + " order by " COLUMN_ID_PROJECT " offset " +
                          std::to_string(offset) + " limit " + std::to_string(Limit) + ""));

    // Query result to /model
    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); ++c)
    {
        std::shared_ptr<Project> project = nullptr;
        project = std::make_shared<Project>();
        // project->Category_id = c[0].as<int>();
        project->Creator_id = c[0].as<int>();
        project->Customer_id = c[1].as<int>();
        project->Name = c[2].as<std::string>();

        ProjectVect.push_back(project);
    }
    conn->disconnect();
    return ProjectVect;
}


//void ProjectRepository::UpdateProjectUserID(int olduid,int newuid){
//    pqxx::work W(*conn.get());
//    std::string str ;
//    W.exec("UPDATE " TABLE_PROJECT " set " COLUMN_CREATOR_ID " = "+ std::to_string(newuid)+" where " COLUMN_CREATOR_ID " = "+ std::to_string(olduid));
//    W.commit();
//    conn->disconnect();
//}

std::vector<std::shared_ptr<ProjectView>> ProjectRepository::GetProjectByUserId(int id)
{

    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<ProjectView>> ProjectViewVect;
    pqxx::result R(n.exec("Select p." COLUMN_ID_PROJECT ",p." COLUMN_NAME ",p." COLUMN_CREATED_AT ",c." COLUMN_CUSTOMERTYPE ",c." COLUMN_COMPANY_NAME
                                ",c." COLUMN_FNAME_CUSTOMER ",c." COLUMN_LNAME_CUSTOMER ",c." COLUMN_ID_CUSTOMER " from " TABLE_PROJECT
                                " as p inner join " TABLE_CUSTOMER " as c on p." COLUMN_CUSTOMER_ID " = c." COLUMN_ID_CUSTOMER " where "
                                COLUMN_CREATOR_ID " = " + std::to_string(id) + "order by p." COLUMN_ID_PROJECT " desc " ));
    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); c++)
    {
        std::shared_ptr<ProjectView> project = nullptr;
        project = std::make_shared<ProjectView>();
        project->Id = c[0].as<int>();
        project->Name = c[1].as<std::string>();
        project->Createdat = c[2].as<std::string>();

        int customerType = c[3].as<int>();

        // if customer type is haghighi should  fill diffrent value
        if (customerType ==2)
        {
            std::string companyName = c[4].as<std::string>();
            project->CustomerName = companyName;
        }
        if(customerType == 1)
        {
            std::string fname = c[5].as<std::string>();
            std::string lname = c[6].as<std::string>();
            project->CustomerName = fname + " " + lname;
        }


        std::string fname = c[7].as<std::string>();
        std::string lname = c[8].as<std::string>();

        project->CreatorName = fname + " " + lname;
        project->Customer_id = c[9].as<int>();
        ProjectViewVect.push_back(project);
    }
    conn->disconnect();
    return ProjectViewVect;
}

std::vector<std::shared_ptr<LabelList>> ProjectRepository::GetLabelList (int id){
    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<LabelList>> labellistvector;
    pqxx::result r(n.exec("SELECT  " COLUMN_ID "," COLUMN_ROW "," COLUMN_COL "," COLUMN_SERIAL " FROM " TABLE_LABEL_LIST
                          " WHERE " COLUMN_ID " =" + std::to_string(id)));
    //Query Result to /model
    for (pqxx::result::const_iterator c = r.begin(); c != r.end(); c++)
    {
        std::shared_ptr<LabelList> labellist = nullptr;
        labellist = std::make_shared<LabelList>();
        labellist->Id = c[0].as<long>();
        labellist->Row = c[1].as<int>();
        labellist->Col = c[2].as<int>();
        labellist->Serial = c[3].as<std::string>();
        labellistvector.push_back(labellist);

    }
    return labellistvector;
}

void ProjectRepository::UpdateLabelList(int id,int n,LabelList labellist[]){
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_LABEL_LIST " WHERE " COLUMN_ID " = " + std::to_string(id));
    for(int i=0;i<n;i++){
    W.exec("INSERT INTO  " TABLE_LABEL_LIST "(" COLUMN_ID "," COLUMN_ROW "," COLUMN_COL "," COLUMN_SERIAL ") "
                         "VALUES ('" + std::to_string(labellist[i].Id) + "','" + std::to_string(labellist[i].Row) + "', '" +
                         std::to_string(labellist[i].Col) + "', '" + labellist[i].Serial + "')");
    }
    W.commit();
    conn->disconnect();
}

std::vector<std::string> ProjectRepository::AllLabelList()
{
    pqxx::nontransaction n(*conn.get());
    std::vector<std::string> labelList;
    pqxx::result r(n.exec("SELECT DISTINCT " COLUMN_LABEL" FROM " TABLE_PROJECT_IMAGE " WHERE " COLUMN_LABEL " != ''" ));
    //Query Result to /model
    for (pqxx::result::const_iterator c = r.begin(); c != r.end(); c++)
        labelList.push_back(c[0].as<std::string>());
    return labelList;
}

std::vector<std::shared_ptr<ProjectImage>> ProjectRepository::getsearchImages (std::string projectIds,std::string userIds,std::string labels)
{
    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<ProjectImage>> projectptrVect;
    std::string query="SELECT  " COLUMN_ID "," COLUMN_VOLTAGE "," COLUMN_CURRENT "," COLUMN_EXPOSURE "," COLUMN_GAMMA "," COLUMN_ORDERX "," COLUMN_ORDERY
                              "," COLUMN_FILENAME "," COLUMN_PROJECT_ID "," COLUMN_IS_EDIT "," COLUMN_LABEL "," COLUMN_NOFPARTS "," COLUMN_NOFROWS "," COLUMN_NOFCOLS
                              "," COLUMN_OPERATOR_ID " FROM " TABLE_PROJECT_IMAGE ;
    if(projectIds.length()){
        query+=" WHERE " COLUMN_PROJECT_ID " in (" + projectIds + " )";
        if(userIds.length())
                query+=" AND " COLUMN_OPERATOR_ID " in (" + userIds +")";
        if(labels.length())
                query+=" AND " COLUMN_LABEL " in (" + labels +")";
    }
    else if(userIds.length()){
        query+=" WHERE " COLUMN_OPERATOR_ID " in (" + userIds + " )";
        if(labels.length())
                query+=" AND " COLUMN_LABEL " in (" + labels +")";
    }
    else if(labels.length())
        query+=" WHERE " COLUMN_LABEL " in (" + labels + " )";

    query+=" order by " COLUMN_ID;

    pqxx::result r(n.exec(query));
    //Query Result to /model
    for (pqxx::result::const_iterator c = r.begin(); c != r.end(); c++){
        std::shared_ptr<ProjectImage> projectImage = nullptr;
        projectImage = std::make_shared<ProjectImage>();

        projectImage->Id = c[0].as<long>();
        projectImage->Voltage = c[1].as<int>();
        projectImage->Current = c[2].as<int>();
        projectImage->Exposure = c[3].as<int>();
        projectImage->Gamma = c[4].as<int>();
        projectImage->OrderX = c[5].as<int>();
        projectImage->OrderY = c[6].as<int>();
        projectImage->Filename = c[7].as<std::string>();
        projectImage->ProjectId= c[8].as<int>();
        projectImage->Is_edit = c[9].as<bool>();
        projectImage->Label = c[10].as<std::string>();
        projectImage->nofparts = c[11].as<int>();
        projectImage->nofrows = c[12].as<int>();
        projectImage->nofcols = c[13].as<int>();
        projectImage->operatorid = c[14].as<int>();
        projectptrVect.push_back(projectImage);
    }
    return projectptrVect;
}

std::vector<std::shared_ptr<ProjectImage>> ProjectRepository::GetProjectImages(int id)
{  
    pqxx::nontransaction n(*conn.get());
    std::vector<std::shared_ptr<ProjectImage>> projectptrVect;
    pqxx::result r(n.exec("SELECT  " COLUMN_ID "," COLUMN_VOLTAGE "," COLUMN_CURRENT "," COLUMN_EXPOSURE "," COLUMN_GAMMA "," COLUMN_ORDERX "," COLUMN_ORDERY
                          "," COLUMN_FILENAME "," COLUMN_PROJECT_ID "," COLUMN_IS_EDIT "," COLUMN_LABEL "," COLUMN_NOFPARTS "," COLUMN_NOFROWS "," COLUMN_NOFCOLS
                          " FROM " TABLE_PROJECT_IMAGE " WHERE " COLUMN_PROJECT_ID " =" + std::to_string(id) + " order by " COLUMN_ID));
    //Query Result to /model
    for (pqxx::result::const_iterator c = r.begin(); c != r.end(); c++)
    {
        std::shared_ptr<ProjectImage> projectImage = nullptr;
        projectImage = std::make_shared<ProjectImage>();

        projectImage->Id = c[0].as<long>();
        projectImage->Voltage = c[1].as<int>();
        projectImage->Current = c[2].as<int>();
        projectImage->Exposure = c[3].as<int>();
        projectImage->Gamma = c[4].as<int>();
        projectImage->OrderX = c[5].as<int>();
        projectImage->OrderY = c[6].as<int>();
        projectImage->Filename = c[7].as<std::string>();
        projectImage->ProjectId= c[8].as<int>();
        projectImage->Is_edit = c[9].as<bool>();
        projectImage->Label = c[10].as<std::string>();
        projectImage->nofparts = c[11].as<int>();
        projectImage->nofrows = c[12].as<int>();
        projectImage->nofcols = c[13].as<int>();
        projectptrVect.push_back(projectImage);
    }
    return projectptrVect;
}

int ProjectRepository::GetRecordCount(){
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*) from " TABLE_PROJECT "");
    for(auto i = R.begin(); i != R.end(); i++){
        RecordCount  = i[0].as<int>();
    }
    conn->disconnect();
    return RecordCount;
}
int ProjectRepository::GetImageCount(){
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*) from " TABLE_PROJECT_IMAGE " ");
    for(auto i = R.begin(); i != R.end(); i++){
        RecordCount  = i[0].as<int>();
    }
    conn->disconnect();
    return RecordCount;
}
int ProjectRepository::GetCertainProjectsImageCount(int id){
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result c= n.exec("Select count(*) from " TABLE_PROJECT_IMAGE " where " COLUMN_PROJECT_ID " = "+std::to_string(id));
    conn->disconnect();
    return c[0][0].as<int>();
}



//int ProjectRepository::GetLastProjectId(){
//    int   lastPrpjectId  ;
//    pqxx::nontransaction n (*conn.get());
//    pqxx::result R= n.exec("SELECT *  FROM " TABLE_PROJECT " WHERE " COLUMN_ID_PROJECT "= (SELECT max (" COLUMN_ID_PROJECT ") FROM " TABLE_PROJECT ");");
//    for(auto i = R.begin(); i != R.end(); i++){
//        lastPrpjectId  = i[0].as<int>();

//    }
//    return lastPrpjectId ;
//}

int ProjectRepository::GetCountLastProjectEdditedImage(){
    int   LastPrpjectId  ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("SELECT count(*)  FROM " TABLE_PROJECT_IMAGE " WHERE " COLUMN_PROJECT_ID " = (SELECT max(" COLUMN_ID_PROJECT ")"
                                                                                                                                        " FROM " TABLE_PROJECT ") and  " COLUMN_IS_EDIT "  = 't' ;");
    for(auto i = R.begin(); i != R.end(); i++){
        LastPrpjectId  = i[0].as<int>();

    }
    return LastPrpjectId ;
}
int ProjectRepository::InsertValidation(std::string name, int creator_id, int Customer_id){
    std::string projectExists ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R = n.exec("Select exists (Select " COLUMN_ID_PROJECT  " from  " TABLE_PROJECT " "
                                                                                           " where " COLUMN_NAME " = '"+name+"');");
    projectExists = R.begin()[0].as<std::string>();
     conn->disconnect();
    if (projectExists == "t") return 1;
    return 0;
}

int ProjectRepository::UpdateValidation(std::string name, int creator_id, int Customer_id , int id ){
    std::string projectExists ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R = n.exec("Select exists (Select " COLUMN_ID_PROJECT  " from  " TABLE_PROJECT " "
                                                                                           " where " COLUMN_NAME " = '"+name+"' and " COLUMN_ID_PROJECT "!=" +std::to_string(id)+");");
    projectExists = R.begin()[0].as<std::string>();
     conn->disconnect();
    if (projectExists == "t") return 1;
    return 0;

}

int ProjectRepository::GetProjectCountByCreator(int id){
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*) from " TABLE_PROJECT " where " COLUMN_CREATOR_ID " = "+std::to_string(id)+"");
    for(auto i = R.begin(); i != R.end(); i++){
        RecordCount  = i[0].as<int>();
    }
    conn->disconnect();
    return RecordCount;
}

int ProjectRepository::GetProjectCountByCustomer(int id){
    int RecordCount ;
    pqxx::nontransaction n (*conn.get());
    pqxx::result R= n.exec("Select count(*) from " TABLE_PROJECT " where " COLUMN_CUSTOMER_ID " = "+std::to_string(id)+"");
//    for(auto i = R.begin(); i != R.end(); i++){
//        RecordCount  = i[0].as<int>();
//    }
    RecordCount  = R.begin()[0].as<int>();
    conn->disconnect();
    return RecordCount;
}

std::vector<std::shared_ptr<TakenImagesonDay>> ProjectRepository::GetCountOfLastWeekTakenImages(){
    pqxx::nontransaction n (*conn.get());
    std::shared_ptr<ProjectImage> GetImageById(int id);
    std::vector<std::shared_ptr<TakenImagesonDay>> lastweekVector ;

    // On this Query Use Time Zone For handle errors that may occur on nowadays  last hour and 7 days ago overlab
    pqxx::result R(n.exec("select extract (dow from date (" COLUMN_CREATED_AT ")), count(1) as count from " TABLE_PROJECT_IMAGE " where date (" COLUMN_CREATED_AT " ) "
                                                                                                                                                                  "between date (now() at time zone 'Asia/Tehran'- interval '6 day') and  date(now() at time zone 'Asia/Tehran') "
                                                                                                                                                                  "group by extract(dow from (date (" COLUMN_CREATED_AT ")))"));



    //query result to model
    for (pqxx::result::const_iterator c = R.begin(); c != R.end(); c++)
    {
        std::shared_ptr<TakenImagesonDay> Day = nullptr;
        Day = std::make_shared<TakenImagesonDay>();
        Day->Dow = c[0].as<int>();
        Day->Count = c[1].as<int>();

        lastweekVector.push_back(Day);
    }
    conn->disconnect();
    return  lastweekVector;
}
std::shared_ptr<LastWorkingTime> ProjectRepository::GetLastWorkingTime(){
    pqxx::nontransaction n (*conn.get());
    std::shared_ptr<LastWorkingTime>LastTime = nullptr;
    LastTime = std::make_shared<LastWorkingTime>();
    LastTime->HasProject = false;
    int time ;
    pqxx::result R (n.exec(" select (select exists (select 1 from " TABLE_PROJECT_IMAGE ")),"
                                                                                        " (select floor ( extract (epoch from (now()- (select " COLUMN_CREATED_AT " from " TABLE_PROJECT_IMAGE " "
                                                                                                                                                                                               " where " COLUMN_ID " = (select max(" COLUMN_ID ")from " TABLE_PROJECT_IMAGE "))))/60))"));



    // on This method Valodate to vaoid null to int or string method hase runned on query
    if (R[0][0].as<std::string>()=="t"){
        time  = R[0][1].as<int>();
        LastTime->Day = time/(24*60);
        int lastDaySecounds = time%(24*60);
        LastTime->Hour = lastDaySecounds /60;
        LastTime ->Minute = lastDaySecounds % 60 ;
        LastTime->HasProject = true;
    }
    conn->disconnect();
    return LastTime;
}

std::shared_ptr<LastProjectDetail> ProjectRepository::GetLastProjectDetail(){
    pqxx::nontransaction n (*conn.get());
    std::shared_ptr<LastProjectDetail> ProjectDetail = std::make_shared<LastProjectDetail>();
    ProjectDetail->Id = 0;
    ProjectDetail->CountAll = 0;
    ProjectDetail->CountEdit = 0;
    ProjectDetail->Name = "WithoutProject";
        pqxx::result p (n.exec(" SELECT (select max(" COLUMN_ID_PROJECT ")"
                               " from " TABLE_PROJECT " ),count(*), (select count(*) from " TABLE_PROJECT_IMAGE " where " COLUMN_IS_EDIT " = 't' ),(select " COLUMN_NAME
                               " from " TABLE_PROJECT " where " COLUMN_ID_PROJECT " = (select max(" COLUMN_ID_PROJECT ") from " TABLE_PROJECT ")) FROM " TABLE_PROJECT_IMAGE
                               " WHERE " COLUMN_PROJECT_ID " = (select max(" COLUMN_ID_PROJECT ") from " TABLE_PROJECT ") ;"));
        if(p.empty() == false && p[0][1].as<int>()!=0){
        ProjectDetail->Id = p[0][0].as<int>();
        ProjectDetail->CountAll = p[0][1].as<int>();
        ProjectDetail->CountEdit = p[0][2].as<int>();
        ProjectDetail->Name = p[0][3].as<std::string>();

    }

    conn->disconnect();
    return ProjectDetail;
}

int ProjectRepository::InsertProjectProfile(ProjectProfile projectProfile)
{
    std::string median = (projectProfile.Median == true)? "t":"f" ;
    std::string sharpen = (projectProfile.Sharpen == true)? "t":"f" ;
    std::string inversion = (projectProfile.Inversion == true)? "t":"f" ;
    std::string normalize = (projectProfile.Normalize == true)? "t":"f" ;

    pqxx::work W(*conn.get());
    int Pid;
    pqxx::result r =W.exec("INSERT INTO  " TABLE_PROJECT_PROFILE "(" COLUMN_MEDIAN "," COLUMN_SHARPEN "," COLUMN_AVERAGE ","
                                                     COLUMN_INVERSION "," COLUMN_NORMALIZE "," COLUMN_GAIN ","
                                                     COLUMN_EXPOSURE "," COLUMN_LOWER_HIST "," COLUMN_UPER_HIST ","
                                                     COLUMN_VOLTAGEE "," COLUMN_CURRENTT "," COLUMN_X ","
                                                     COLUMN_Y "," COLUMN_MAG "," COLUMN_TILT ","
                                                     COLUMN_Z "," COLUMN_S "," COLUMN_DZ "," COLUMN_SZ ") VALUES ('" +
                                                     median +  "','" + sharpen +  "','" + std::to_string(projectProfile.Average) + "','" +
                                                     inversion + "','" + normalize + "','" + std::to_string(projectProfile.Gain) + "','" +
                                                     std::to_string(projectProfile.Exposure) + "','" + std::to_string(projectProfile.Lower_hist) + "','" + std::to_string(projectProfile.Uper_hist) + "','" +
                                                     std::to_string(projectProfile.Voltage) + "','" + std::to_string(projectProfile.Current) + "','" + std::to_string(projectProfile.X) + "','" +
                                                     std::to_string(projectProfile.Y) + "','" + std::to_string(projectProfile.Mag) + "','" + std::to_string(projectProfile.Tilt) + "','" +
                                                     std::to_string(projectProfile.Z) + "','" + std::to_string(projectProfile.S) + "','" + std::to_string(projectProfile.Dz) + "','" + std::to_string(projectProfile.Sz) + "')" +
                                                     "RETURNING" + COLUMN_ID_PROJECT_PROFILE );
    W.commit();
    conn->disconnect();
    if(!r.empty())
    {
        Pid = r.at(0)[0].as<int>();
    }
    return Pid;
}

int ProjectRepository::UpdateProjectProfileById(int id, ProjectProfile projectProfile)
{
    std::string median = (projectProfile.Median == true)? "t":"f" ;
    std::string sharpen = (projectProfile.Sharpen == true)? "t":"f" ;
    std::string inversion = (projectProfile.Inversion == true)? "t":"f" ;
    std::string normalize = (projectProfile.Normalize == true)? "t":"f" ;

    pqxx::work W(*conn.get());
    int Pid;
    pqxx::result r = W.exec("UPDATE " TABLE_PROJECT_PROFILE " set "
                                      COLUMN_MEDIAN "  = '" + median + "' , " +
                                      COLUMN_SHARPEN " = '" + sharpen +  "' , " +
                                      COLUMN_AVERAGE " = '" + std::to_string(projectProfile.Average) +  "' , " +
                                      COLUMN_INVERSION " = '" + inversion +  "' , " +
                                      COLUMN_NORMALIZE " = '" + normalize +  "' , " +
                                      COLUMN_GAIN " = '" + std::to_string(projectProfile.Gain) +  "' , " +
                                      COLUMN_EXPOSURE " = '" + std::to_string(projectProfile.Exposure) +  "' , " +
                                      COLUMN_LOWER_HIST " = '" + std::to_string(projectProfile.Lower_hist) +  "' , " +
                                      COLUMN_UPER_HIST " = '" + std::to_string(projectProfile.Uper_hist) +  "' , " +
                                      COLUMN_VOLTAGEE " = '" + std::to_string(projectProfile.Voltage) +  "' , " +
                                      COLUMN_CURRENTT " = '" + std::to_string(projectProfile.Current) +  "' , " +
                                      COLUMN_X " = '" + std::to_string(projectProfile.X) +  "' , " +
                                      COLUMN_Y " = '" + std::to_string(projectProfile.Y) +  "' , " +
                                      COLUMN_MAG " = '" + std::to_string(projectProfile.Mag) +  "' , " +
                                      COLUMN_TILT " = '" + std::to_string(projectProfile.Tilt) +  "' , " +
                                      COLUMN_Z " = '" + std::to_string(projectProfile.Z) +  "' , " +
                                      COLUMN_S " = '" + std::to_string(projectProfile.S) +  "' , " +
                                      COLUMN_DZ " = '" + std::to_string(projectProfile.Dz) +  "' , " +
                                      COLUMN_SZ " = '" + std::to_string(projectProfile.Sz) +  "' , " +
                            " WHERE " COLUMN_ID_PROJECT_PROFILE " = '" + std::to_string(id) + "'" +
                            " RETURNING " COLUMN_ID_PROJECT_PROFILE);
    W.commit();
    conn->disconnect();
    if(!r.empty())
    {
        Pid = r.at(0)[0].as<int>();
    }
    return Pid;
}

std::shared_ptr<ProjectProfile> ProjectRepository::GetProjectProfileById(int id)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT * FROM " TABLE_PROJECT_PROFILE " WHERE " COLUMN_ID_PROJECT_PROFILE " = '" + std::to_string(id)+"'"));

    std::shared_ptr<ProjectProfile> projectProfile = nullptr;
    projectProfile = std::make_shared<ProjectProfile>();
    //Query result to model
    if (p.empty()==false)
    {
        projectProfile->Id = p[0][0].as<int>();
        projectProfile->Median = p[0][1].as<bool>();
        projectProfile->Sharpen = p[0][2].as<bool>();
        projectProfile->Average = p[0][3].as<int>();
        projectProfile->Inversion = p[0][4].as<bool>();
        projectProfile->Normalize = p[0][5].as<bool>();
        projectProfile->Gain = p[0][6].as<int>();
        projectProfile->Exposure = p[0][7].as<int>();
        projectProfile->Lower_hist = p[0][8].as<int>();
        projectProfile->Uper_hist = p[0][9].as<int>();
        projectProfile->Voltage = p[0][10].as<int>();
        projectProfile->Current = p[0][11].as<int>();
        projectProfile->X = p[0][12].as<int>();
        projectProfile->Y = p[0][13].as<int>();
        projectProfile->Mag = p[0][14].as<int>();
        projectProfile->Tilt = p[0][15].as<int>();
        projectProfile->Z = p[0][16].as<int>();
        projectProfile->S = p[0][17].as<int>();
        projectProfile->Dz = p[0][18].as<int>();
        projectProfile->Sz = p[0][19].as<int>();
    }
    return projectProfile;
}

int ProjectRepository::InsertWhithReturningId(Project project){
    pqxx::work W(*conn.get());
    int Pid;
    pqxx::result r = (W.exec("INSERT INTO " TABLE_PROJECT " (" COLUMN_CREATOR_ID ", " COLUMN_CUSTOMER_ID ", " COLUMN_NAME ") "
                                                                                                                          "VALUES ( " +std::to_string(project.Creator_id) + "," +
                             std::to_string(project.Customer_id) + ", '" + project.Name + "' ) RETURNING " COLUMN_ID_PROJECT ";"));
    W.commit();
    conn->disconnect();
    if(!r.empty())
    {
        Pid = r.at(0)[0].as<int>();
    }
    return Pid;
}
