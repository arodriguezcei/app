codeunit 7043040 "Menu Departamentos VAL"
{
    [EventSubscriber(ObjectType::Codeunit, 7000272, 'OnAfterCreateLinesBase', '', true, true)]
    local procedure OnAfterCreateLinesBaseVAL()
    var
        UpdateDepartments: Codeunit "QHT Base Update Departments";
        AccountType: Enum "G/L Account Type";
        ObjectType: option " ","Table",Form,"Report",Dataport,"Codeunit","XMLport",,"Page","Query";
    begin
        if UpdateDepartments.InsertCreateLine('9', 'Personalizaciones THB', 0, ObjectType::" ", AccountType::Heading, 1) then;

        //Listas
        if UpdateDepartments.InsertCreateLine('900', 'Listas', 0, ObjectType::" ", AccountType::Heading, 2) then;
        if UpdateDepartments.InsertCreateLine('90010', 'Info Productos THB', 50001, ObjectType::Page, AccountType::Posting, 3) then;

        //Tareas
        //if UpdateDepartments.InsertCreateLine('910', 'Tareas', 0, ObjectType::" ", AccountType::Heading, 2) then;
        //if UpdateDepartments.InsertCreateLine('91010', 'Comercializar Reservas', 50000, ObjectType::Codeunit, AccountType::Posting, 3) then;

        //Informes y análisis
        if UpdateDepartments.InsertCreateLine('920', 'Informes y análisis', 0, ObjectType::" ", AccountType::Heading, 2) then;
        if UpdateDepartments.InsertCreateLine('92010', 'Histórico ocupantes repetidores THB', 50006, ObjectType::Report, AccountType::Posting, 3) then;
        if UpdateDepartments.InsertCreateLine('92020', 'Ocupación y Producción x TTOO THB', 50001, ObjectType::Report, AccountType::Posting, 3) then;
        if UpdateDepartments.InsertCreateLine('92030', 'Ocupantes por Nacionalidad THB', 50003, ObjectType::Report, AccountType::Posting, 3) then;
        if UpdateDepartments.InsertCreateLine('92040', 'Estadístico comparativo THB', 7012452, ObjectType::Page, AccountType::Posting, 3) then;

    end;
}