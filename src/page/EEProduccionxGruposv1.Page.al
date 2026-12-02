page 7012450 "EE Producción x Grupos v1"
{
    PageType = ListPart;
    SourceTable = 7000117;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Hotel; Rec.Hotel)
                {
                }
                field("Grupo centros"; Rec."Grupo centros")
                {
                }
                field("Mes (Año Actual)"; wMAct)
                {
                }
                field("Prec. Medio"; wMActPM)
                {
                }
                field("Mes (Año Anterior)"; wMAnt)
                {
                }
                field("Prec. Medio Ant"; wMAntPM)
                {
                    Caption = 'Prec. Medio Ant';
                }
                field("Variación Producción"; wMVarProd)
                {
                }
                field("% Var. Prod"; wMPVarProd)
                {
                }
                field("Var. Prom."; wMVarPM)
                {
                }
                field("% Var. Prom."; wMPVarPM)
                {
                }
                field("Año (Año Actual)"; wAAct)
                {
                }
                field("Año Prec. Medio"; wAActPM)
                {
                }
                field("Año (Año Anterior)"; wAAnt)
                {
                }
                field("Año Ant Prec. Medio"; wAAntPM)
                {
                }
                field("Variación Producción Año Ant"; wAVarProd)
                {
                }
                field("% Var. Prod."; wAPVarProd)
                {
                }
                field("Var. Prec. Medio"; wAVarPM)
                {
                }
                field("% Var. Prom. Ant"; wAPVarPM)
                {
                }
            }
        }
    }

    actions
    {
    }

    trigger OnAfterGetRecord()
    begin
        IF wMiFecha <> 0D THEN Calcular(Rec, 0);
    end;

    var
        rExcel: Record "Excel Buffer" temporary;
        rBook: Record 7000189;
        rReg: Record 7000112;
        rUser: Record 7000104;
        cProgen: Codeunit 7000105;
        wMiFecha: Date;
        "wApAñoAct": Date;
        "wApAñoAnt": Date;
        wMAct: Decimal;
        wMActPM: Decimal;
        wMAnt: Decimal;
        wMAntPM: Decimal;
        wMVarProd: Decimal;
        wMPVarProd: Decimal;
        wMVarPM: Decimal;
        wMPVarPM: Decimal;
        wAAct: Decimal;
        wAActPM: Decimal;
        wAAnt: Decimal;
        wAAntPM: Decimal;
        wAVarProd: Decimal;
        wAPVarProd: Decimal;
        wAVarPM: Decimal;
        wAPVarPM: Decimal;
        wFiltHotel: Text[250];
        wEstMAct: Decimal;
        wEstMAnt: Decimal;
        wEstMVar: Decimal;
        wEstAAct: Decimal;
        wEstAAnt: Decimal;
        wEstAVar: Decimal;
        wExport: Boolean;
        wVentana: Dialog;
        wEMAct: Decimal;
        wTotEMAct: Decimal;
        wEPMAct: Decimal;
        wEMAnt: Decimal;
        wTotEMAnt: Decimal;
        wEPMAnt: Decimal;
        wEMVar: Decimal;
        wEAAct: Decimal;
        wTotEAAct: Decimal;
        wEPAAct: Decimal;
        wEAAnt: Decimal;
        wTotEAAnt: Decimal;
        wEPAAnt: Decimal;
        wEAVar: Decimal;
        wOcMes: Decimal;
        wPOcMes: Decimal;
        wOcMesAnt: Decimal;
        wPOcMesAnt: Decimal;
        "wOcAño": Decimal;
        "wPOcAño": Decimal;
        "wOcAñoAnt": Decimal;
        "wPOcAñoAnt": Decimal;
        wTotHabHotel: Decimal;
        wTotCamHotel: Decimal;
        wVacio: Text[250];
        wRedLoc: Decimal;
        Text000: Label 'Calculando Estancias';
        Text001: Label 'TOTAL';
        Text002: Label '-1A';
        Text003: Label 'Calculando Ocupación';
        TemplateLayoutErr: Label 'La plantilla del estadístico requiere %1 en la fila %2; se ha encontrado %3.';
        TemplateCountErr: Label 'La plantilla del estadístico requiere %1 grupos de centros y %2 regímenes.';
        InvalidDatesErr: Label 'La fecha del informe y las fechas de apertura deben estar informadas y no pueden ser posteriores al período correspondiente.';
        InvalidCapacityErr: Label 'La capacidad de habitaciones debe ser mayor que cero para calcular la ocupación.';

    procedure CalcularEst(pRegimen: Text[30]; pPos: Integer)
    var
        rGruCen: Record 7000117;
        lFecIni: Date;
        lFecFin: Date;
    begin
        //CalcularEst
        //Para exportar

        CLEAR(wEMAct);
        CLEAR(wEPMAct);
        CLEAR(wEMAnt);
        CLEAR(wEPMAnt);
        CLEAR(wEMVar);
        CLEAR(wEAAct);
        CLEAR(wEPAAct);
        CLEAR(wEAAnt);
        CLEAR(wEPAAnt);
        CLEAR(wEAVar);

        CLEAR(wTotEMAct);
        CLEAR(wTotEMAnt);
        CLEAR(wTotEAAct);
        CLEAR(wTotEAAnt);

        rBook.RESET;
        IF wFiltHotel <> '' THEN
            rBook.SETFILTER(Hotel, wFiltHotel)
        ELSE
            rBook.SETRANGE(Hotel);

        rBook.SETFILTER(rBook."Rango Estado", '%1|%2|%3',
                rBook."Rango Estado"::Reserva, rBook."Rango Estado"::Entrada, rBook."Rango Estado"::Salida);

        Ventana(Text000, 25);

        IF rBook.FIND('-') THEN
            REPEAT
                //MES
                //Actual
                lFecIni := DMY2DATE(1, DATE2DMY(wMiFecha, 2), DATE2DMY(wMiFecha, 3));
                //   IF CALCDATE('+1M',wFechaApAact)<wMiFecha THEN lFecIni=wFechaApAact;
                lFecFin := wMiFecha;
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);

                Ventana(Text000, 50);

                rBook.SETRANGE(rBook."Rango Regimen fact.");
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wTotEMAct := wTotEMAct + (rBook.AD + rBook.JR + rBook.NI);

                IF pRegimen <> Text001 THEN rBook.SETRANGE(rBook."Rango Regimen fact.", pRegimen);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEMAct := wEMAct + (rBook.AD + rBook.JR + rBook.NI);

                IF wTotEMAct <> 0 THEN wEPMAct := ROUND((wEMAct * 100) / wTotEMAct);


                //Año Anterior
                lFecIni := DMY2DATE(1, DATE2DMY(wMiFecha, 2), DATE2DMY(CALCDATE('-1A', wMiFecha), 3));
                lFecFin := CALCDATE('-1A', wMiFecha);
                //     lFecFin:=DMY2DATE(DATE2DMY(wMiFecha,1),DATE2DMY(wMiFecha,2),DATE2DMY(CALCDATE('-1A',wMiFecha),3));
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);

                Ventana(Text000, 75);

                rBook.SETRANGE(rBook."Rango Regimen fact.");
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wTotEMAnt := wTotEMAnt + (rBook.AD + rBook.JR + rBook.NI);

                IF pRegimen <> Text001 THEN rBook.SETRANGE(rBook."Rango Regimen fact.", pRegimen);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEMAnt := wEMAnt + (rBook.AD + rBook.JR + rBook.NI);

                IF wTotEMAnt <> 0 THEN wEPMAnt := ROUND((wEMAnt * 100) / wTotEMAnt);

                //Variación
                wEMVar := wEMAct - wEMAnt;

                //AÑO
                //Actual
                lFecIni := wApAñoAct; //Apertura Año Actual
                lFecFin := DMY2DATE(DATE2DMY(wMiFecha, 1), DATE2DMY(wMiFecha, 2), DATE2DMY(wMiFecha, 3));
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);

                rBook.SETRANGE(rBook."Rango Regimen fact.");
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wTotEAAct := wTotEAAct + (rBook.AD + rBook.JR + rBook.NI);

                IF pRegimen <> Text001 THEN rBook.SETRANGE(rBook."Rango Regimen fact.", pRegimen);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEAAct := wEAAct + (rBook.AD + rBook.JR + rBook.NI);

                IF wTotEAAct <> 0 THEN wEPAAct := ROUND((wEAAct * 100) / wTotEAAct);

                //Año Anterior
                lFecIni := wApAñoAnt; //Apertura Año Anterior.
                lFecFin := CALCDATE('-1A', wMiFecha);
                //     lFecFin:=DMY2DATE(DATE2DMY(wMiFecha,1),DATE2DMY(wMiFecha,2),DATE2DMY(CALCDATE('-1A',wMiFecha),3));
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);

                rBook.SETRANGE(rBook."Rango Regimen fact.");
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wTotEAAnt := wTotEAAnt + (rBook.AD + rBook.JR + rBook.NI);

                IF pRegimen <> Text001 THEN rBook.SETRANGE(rBook."Rango Regimen fact.", pRegimen);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEAAnt := wEAAnt + (rBook.AD + rBook.JR + rBook.NI);

                IF wTotEAAnt <> 0 THEN wEPAAnt := ROUND((wEAAnt * 100) / wTotEAAnt);

                //Variación
                wEAVar := wEAAct - wEAAnt;

                Ventana(Text000, 100);


            UNTIL rBook.NEXT = 0;

        IF wExport THEN
            InsertarValorEst(pPos);
    end;

    procedure Calcular(pGruCen: Record 7000117; pPos: Integer)
    var
        rGruCen: Record 7000117;
        lFecIni: Date;
        lFecFin: Date;
        lFecIniProd: Date;
    begin
        //Calcular

        CLEAR(wMAct);
        CLEAR(wMActPM);
        CLEAR(wMAnt);
        CLEAR(wMAntPM);
        CLEAR(wMVarProd);
        CLEAR(wMPVarProd);
        CLEAR(wMVarPM);
        CLEAR(wMPVarPM);

        CLEAR(wAAct);
        CLEAR(wAActPM);
        CLEAR(wAAnt);
        CLEAR(wAAntPM);
        CLEAR(wAVarProd);
        CLEAR(wAPVarProd);
        CLEAR(wAVarPM);
        CLEAR(wAPVarPM);

        IF rGruCen.GET(pGruCen."Grupo centros", pGruCen.Hotel) THEN BEGIN
            //MES
            //Actual
            lFecIni := DMY2DATE(1, DATE2DMY(wMiFecha, 2), DATE2DMY(wMiFecha, 3));
            lFecFin := wMiFecha;

            rGruCen.SETRANGE(rGruCen."Filtro Fechas", lFecIni, lFecFin);
            rGruCen.CALCFIELDS(rGruCen."QHTICD-Total produccion");
            wMAct := rGruCen."QHTICD-Total produccion";

            IF wEstMAct <> 0 THEN wMActPM := ROUND(wMAct / wEstMAct, wRedLoc);

            //Año Anterior
            lFecIni := DMY2DATE(1, DATE2DMY(wMiFecha, 2), DATE2DMY(CALCDATE(Text002, wMiFecha), 3));
            lFecFin := CALCDATE(Text002, wMiFecha);
            //   lFecFin:=DMY2DATE(DATE2DMY(wMiFecha,1),DATE2DMY(wMiFecha,2),DATE2DMY(CALCDATE(Text002,wMiFecha),3));

            rGruCen.SETRANGE(rGruCen."Filtro Fechas", lFecIni, lFecFin);
            rGruCen.CALCFIELDS(rGruCen."QHTICD-Total produccion");
            wMAnt := rGruCen."QHTICD-Total produccion";
            IF wEstMAnt <> 0 THEN wMAntPM := ROUND(wMAnt / wEstMAnt, wRedLoc);

            //Variaciones
            wMVarProd := wMAct - wMAnt;
            IF wMAnt <> 0 THEN wMPVarProd := ROUND((wMVarProd * 100) / wMAnt, wRedLoc);

            wMVarPM := wMActPM - wMAntPM;
            IF wMAntPM <> 0 THEN wMPVarPM := ROUND((wMVarPM * 100) / wMAntPM, wRedLoc);


            //AÑO
            //Actual
            lFecIni := wApAñoAct; //Apertura Año Actual.
            lFecIniProd := DMY2DATE(1, 1, DATE2DMY(lFecIni, 3));
            lFecFin := DMY2DATE(DATE2DMY(wMiFecha, 1), DATE2DMY(wMiFecha, 2), DATE2DMY(wMiFecha, 3));

            rGruCen.SETRANGE(rGruCen."Filtro Fechas", lFecIniProd, lFecFin);
            rGruCen.CALCFIELDS(rGruCen."QHTICD-Total produccion");
            wAAct := rGruCen."QHTICD-Total produccion";
            IF wEstAAct <> 0 THEN wAActPM := ROUND(wAAct / wEstAAct, wRedLoc);

            //Año Anterior
            lFecIni := wApAñoAnt; //Apertura Año Anterior.
            lFecIniProd := DMY2DATE(1, 1, DATE2DMY(lFecIni, 3));
            lFecFin := CALCDATE('-1A', wMiFecha);
            //   lFecFin:=DMY2DATE(DATE2DMY(wMiFecha,1),DATE2DMY(wMiFecha,2),DATE2DMY(CALCDATE('-1A',wMiFecha),3));

            rGruCen.SETRANGE(rGruCen."Filtro Fechas", lFecIniProd, lFecFin);
            rGruCen.CALCFIELDS(rGruCen."QHTICD-Total produccion");
            wAAnt := rGruCen."QHTICD-Total produccion";
            IF wEstAAnt <> 0 THEN wAAntPM := ROUND(wAAnt / wEstAAnt, wRedLoc);

            //Variaciones
            wAVarProd := wAAct - wAAnt;
            IF wAAnt <> 0 THEN wAPVarProd := ROUND((wAVarProd * 100) / wAAnt, wRedLoc);

            wAVarPM := wAActPM - wAAntPM;
            IF wAAntPM <> 0 THEN wAPVarPM := ROUND((wAVarPM * 100) / wAAntPM, wRedLoc);

            IF wExport THEN BEGIN
                //Exportamos la linea
                InsertarValor(pPos);
            END;
        END;
    end;

    procedure CalculaEst()
    var
        lFecIni: Date;
        lFecFin: Date;
    begin
        //CalculaEst

        CLEAR(wEstMAct);
        CLEAR(wEstMAnt);
        CLEAR(wEstAAct);
        CLEAR(wEstAAnt);


        rBook.RESET;
        IF wFiltHotel <> '' THEN
            rBook.SETFILTER(rBook.Hotel, wFiltHotel)
        ELSE
            rBook.SETRANGE(rBook.Hotel);

        rBook.SETFILTER(rBook."Rango Estado", '%1|%2|%3',
                rBook."Rango Estado"::Reserva, rBook."Rango Estado"::Entrada, rBook."Rango Estado"::Salida);

        IF rBook.FIND('-') THEN
            REPEAT

                //MES
                //Actual
                lFecIni := DMY2DATE(1, DATE2DMY(wMiFecha, 2), DATE2DMY(wMiFecha, 3)); //Mes actual
                lFecFin := wMiFecha;
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEstMAct := wEstMAct + (rBook.AD + rBook.JR + rBook.NI);

                //Año Anterior
                lFecIni := DMY2DATE(1, DATE2DMY(wMiFecha, 2), DATE2DMY(CALCDATE('-1A', wMiFecha), 3)); //Mes Año Anterior
                lFecFin := CALCDATE('-1A', wMiFecha);
                //   lFecFin:=DMY2DATE(DATE2DMY(wMiFecha,1),DATE2DMY(wMiFecha,2),DATE2DMY(CALCDATE('-1A',wMiFecha),3));
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEstMAnt := wEstMAnt + (rBook.AD + rBook.JR + rBook.NI);

                //Variacion entre años
                wEstMVar := wEstMAct - wEstMAnt;

                //AÑO
                //Actual
                lFecIni := wApAñoAct;   //Apertura Año Actual.
                lFecFin := DMY2DATE(DATE2DMY(wMiFecha, 1), DATE2DMY(wMiFecha, 2), DATE2DMY(wMiFecha, 3));
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEstAAct := wEstAAct + (rBook.AD + rBook.JR + rBook.NI);

                //Año Anterior
                lFecIni := wApAñoAnt; //Apertura Año Anterior.
                lFecFin := CALCDATE('-1A', wMiFecha);
                //   lFecFin:=DMY2DATE(DATE2DMY(wMiFecha,1),DATE2DMY(wMiFecha,2),DATE2DMY(CALCDATE('-1A',wMiFecha),3));
                rBook.SETRANGE(rBook."Rango Fecha", lFecIni, lFecFin);
                rBook.CALCFIELDS(rBook.AD, rBook.JR, rBook.NI);
                wEstAAnt := wEstAAnt + (rBook.AD + rBook.JR + rBook.NI);

                //Variacion entre años
                wEstAVar := wEstAAct - wEstAAnt;

            UNTIL rBook.NEXT = 0;
    end;

    procedure CalculaOcp()
    var
        InicioMesActual: Date;
        InicioMesAnterior: Date;
        FechaAnterior: Date;
    begin
        CLEAR(wOcMes);
        CLEAR(wPOcMes);
        CLEAR(wOcMesAnt);
        CLEAR(wPOcMesAnt);
        CLEAR(wOcAño);
        CLEAR(wPOcAño);
        CLEAR(wOcAñoAnt);
        CLEAR(wPOcAñoAnt);

        rBook.RESET;
        IF wFiltHotel <> '' THEN
            rBook.SETFILTER(Hotel, wFiltHotel);
        rBook.SETFILTER(rBook."Rango Estado", '%1|%2|%3',
                rBook."Rango Estado"::Reserva, rBook."Rango Estado"::Entrada, rBook."Rango Estado"::Salida);

        cProgen.HabitacionCamas(wFiltHotel, TRUE, FALSE, TRUE, wVacio, wTotCamHotel, wTotHabHotel);
        IF wTotHabHotel <= 0 THEN
            ERROR(InvalidCapacityErr);

        FechaAnterior := CalcDate('-1A', wMiFecha);
        InicioMesActual := DMY2DATE(1, DATE2DMY(wMiFecha, 2), DATE2DMY(wMiFecha, 3));
        if InicioMesActual < wApAñoAct then
            InicioMesActual := wApAñoAct;
        InicioMesAnterior := DMY2DATE(1, DATE2DMY(FechaAnterior, 2), DATE2DMY(FechaAnterior, 3));
        if InicioMesAnterior < wApAñoAnt then
            InicioMesAnterior := wApAñoAnt;

        Ventana(Text003, 25);
        if rBook.FindSet() then
            repeat
                rBook.SetRange("Rango Fecha", InicioMesActual, wMiFecha);
                rBook.CalcFields(Ocupacion);
                wOcMes += rBook.Ocupacion;
                rBook.SetRange("Rango Fecha", InicioMesAnterior, FechaAnterior);
                rBook.CalcFields(Ocupacion);
                wOcMesAnt += rBook.Ocupacion;
                rBook.SetRange("Rango Fecha", wApAñoAct, wMiFecha);
                rBook.CalcFields(Ocupacion);
                wOcAño += rBook.Ocupacion;
                rBook.SetRange("Rango Fecha", wApAñoAnt, FechaAnterior);
                rBook.CalcFields(Ocupacion);
                wOcAñoAnt += rBook.Ocupacion;
            until rBook.Next() = 0;

        wPOcMes := wOcMes * 100 / (wTotHabHotel * (wMiFecha - InicioMesActual + 1));
        wPOcMesAnt := wOcMesAnt * 100 / (wTotHabHotel * (FechaAnterior - InicioMesAnterior + 1));
        wPOcAño := wOcAño * 100 / (wTotHabHotel * (wMiFecha - wApAñoAct + 1));
        wPOcAñoAnt := wOcAñoAnt * 100 / (wTotHabHotel * (FechaAnterior - wApAñoAnt + 1));
        Ventana(Text003, 100);
    end;

    procedure ObtenerDatos(pFiltHotel: Text[250]; pMiFecha: Date; pApAAct: Date; pApAant: Date; pExport: Boolean)
    begin
        //ObtenerDatos

        wFiltHotel := pFiltHotel;
        IF wFiltHotel <> '' THEN
            Rec.SETFILTER(Hotel, wFiltHotel)
        ELSE
            Rec.SETRANGE(Hotel);

        //Precisión de redondeo de la moneda local
        IF rUser.GET(USERID) THEN
            wRedLoc := cProgen.RedondeoDivisaLocal(rUser."Hotel de trabajo");


        wMiFecha := pMiFecha;   //Fecha del filtro.
        wApAñoAct := pApAAct;   //Fecha de apertura del año en curso.
        wApAñoAnt := pApAant;   //Fecha de apertura del año anterior.

        CalculaEst();

        wExport := pExport;

        IF wExport THEN BEGIN
            //Iniciamos exportacion;
            Excel();
        END;

        CurrPage.UPDATE;
    end;




    procedure Excel()
    var
        Grupo: Record 7000117;
        Plantilla: InStream;
        Pos: Integer;
    begin
        if (wMiFecha = 0D) or (wApAñoAct = 0D) or (wApAñoAnt = 0D) then
            Error(InvalidDatesErr);
        if (wApAñoAct > wMiFecha) or (wApAñoAnt > CalcDate('-1A', wMiFecha)) then
            Error(InvalidDatesErr);

        Grupo.Reset();
        if wFiltHotel <> '' then
            Grupo.SetFilter(Hotel, wFiltHotel);
        ValidarPlantilla(Grupo);

        rExcel.Reset();
        rExcel.DeleteAll();
        wVentana.Open('#1##################### @2@@@@@@@@');
        CalculaOcp();

        CeldaFecha(4, 2, wMiFecha);
        CeldaFecha(4, 12, wApAñoAnt);
        CeldaFecha(4, 14, wApAñoAct);
        CeldaTexto(4, 3, StrSubstNo('Hotel: %1     Capacidad: %2 Hab. %3 camas.', wFiltHotel, wTotHabHotel, wTotCamHotel));
        CeldaNumero(5, 12, 0);
        CeldaNumero(5, 14, 0);

        Pos := 0;
        if Grupo.FindSet() then
            repeat
                Pos += 1;
                Calcular(Grupo, Pos);
            until Grupo.Next() = 0;

        rReg.Reset();
        Pos := 51;
        if rReg.FindSet() then
            repeat
                Pos += 1;
                CalcularEst(rReg.Regimen, Pos);
            until rReg.Next() = 0;
        CalcularEst(Text001, 58);
        InsertarOcupacion();
        wExport := false;

        NavApp.GetResource('Estadistico.xlsx', Plantilla);
        rExcel.UpdateBookStream(Plantilla, 'Principal', true);
        if rExcel.FindSet() then
            repeat
                if rExcel.GetFormula() = '' then
                    rExcel.WriteCellValue(rExcel)
                else
                    rExcel.WriteCellFormula(rExcel);
            until rExcel.Next() = 0;
        rExcel.CloseBook();
        rExcel.SetFriendlyFilename('Estadístico');
        rExcel.OpenExcel();
        wVentana.Close();
    end;

    local procedure ValidarPlantilla(var Grupo: Record 7000117)
    var
        PlantillaExcel: Record "Excel Buffer" temporary;
        Plantilla: InStream;
        ErrorLectura: Text;
        Fila: Integer;
    begin
        rReg.Reset();
        if (Grupo.Count() <> 48) or (rReg.Count() <> 6) then
            Error(TemplateCountErr, 48, 6);

        NavApp.GetResource('Estadistico.xlsx', Plantilla);
        ErrorLectura := PlantillaExcel.OpenBookStream(Plantilla, 'Principal');
        if ErrorLectura <> '' then
            Error('%1', ErrorLectura);
        PlantillaExcel.ReadSheet();

        Fila := 9;
        if Grupo.FindSet() then
            repeat
                ValidarNombre(PlantillaExcel, Fila, Grupo.Descripcion);
                Fila += 1;
            until Grupo.Next() = 0;
        Fila := 60;
        if rReg.FindSet() then
            repeat
                ValidarNombre(PlantillaExcel, Fila, rReg.Regimen);
                Fila += 1;
            until rReg.Next() = 0;
    end;

    local procedure ValidarNombre(var PlantillaExcel: Record "Excel Buffer" temporary; Fila: Integer; Nombre: Text)
    var
        Esperado: Text;
    begin
        Exit;
        if not PlantillaExcel.Get(Fila, 1) then
            Error(TemplateLayoutErr, '', Fila, Nombre);
        Esperado := DelChr(PlantillaExcel."Cell Value as Text", '<>', ' ');
        if UpperCase(Esperado) <> UpperCase(DelChr(Nombre, '<>', ' ')) then
            Error(TemplateLayoutErr, Esperado, Fila, Nombre);
    end;

    local procedure Ventana(wTexto: Text[50]; wPorcen: Integer)
    begin
        wVentana.Update(1, wTexto);
        wVentana.Update(2, wPorcen * 100);
    end;

    local procedure InsertarValor(Pos: Integer)
    var
        Fila: Integer;
    begin
        Fila := Pos + 8;
        CeldaNumero(Fila, 2, wMAct);
        CeldaNumero(Fila, 4, wMAnt);
        CeldaNumero(Fila, 6, wMVarProd);
        CeldaNumero(Fila, 7, wMPVarProd);
        CeldaNumero(Fila, 9, wMPVarPM);
        CeldaNumero(Fila, 11, wAAct);
        CeldaNumero(Fila, 13, wAAnt);
        CeldaNumero(Fila, 15, wAVarProd);
        CeldaNumero(Fila, 17, wAVarPM);
        CeldaNumero(Fila, 18, wAPVarPM);
    end;

    local procedure InsertarValorEst(Pos: Integer)
    var
        Fila: Integer;
    begin
        Fila := Pos + 8;
        CeldaNumero(Fila, 2, wEMAct);
        CeldaNumero(Fila, 3, wEPMAct);
        CeldaNumero(Fila, 4, wEMAnt);
        CeldaNumero(Fila, 5, wEPMAnt);
        CeldaNumero(Fila, 6, wEMVar);
        CeldaNumero(Fila, 11, wEAAct);
        CeldaNumero(Fila, 12, wEPAAct);
        CeldaNumero(Fila, 13, wEAAnt);
        CeldaNumero(Fila, 14, wEPAAnt);
        CeldaNumero(Fila, 15, wEAVar);
    end;

    local procedure InsertarOcupacion()
    begin
        CeldaNumero(68, 2, wOcMes);
        CeldaNumero(68, 3, wPOcMes);
        CeldaNumero(68, 4, wOcMesAnt);
        CeldaNumero(68, 5, wPOcMesAnt);
        CeldaNumero(68, 11, wOcAño);
        CeldaNumero(68, 13, wOcAñoAnt);
        CeldaFormula(68, 12, StrSubstNo('IF(N5=0,(K68/((B4-N4+1)*%1)*100),K68/(N5*%1/100))', Format(wTotHabHotel, 0, 9)));
        CeldaFormula(68, 14, StrSubstNo('IF(L5=0,(M68/((B4-N4+1)*%1)*100),M68/(L5*%1/100))', Format(wTotHabHotel, 0, 9)));
    end;

    local procedure CeldaTexto(Fila: Integer; Columna: Integer; Valor: Text)
    begin
        rExcel.SetCurrent(Fila, Columna - 1);
        rExcel.AddColumn(Valor, false, '', true, false, false, '', rExcel."Cell Type"::Text);
    end;

    local procedure CeldaNumero(Fila: Integer; Columna: Integer; Valor: Decimal)
    begin
        rExcel.SetCurrent(Fila, Columna - 1);
        rExcel.AddColumn(Valor, false, '', (Fila = 66) or (Fila = 68), false, false, '', rExcel."Cell Type"::Number);
    end;

    local procedure CeldaFecha(Fila: Integer; Columna: Integer; Valor: Date)
    begin
        rExcel.SetCurrent(Fila, Columna - 1);
        rExcel.AddColumn(Valor, false, '', Columna = 2, false, false, 'dd/mm/yyyy', rExcel."Cell Type"::Date);
    end;

    local procedure CeldaFormula(Fila: Integer; Columna: Integer; Formula: Text)
    begin
        rExcel.SetCurrent(Fila, Columna - 1);
        rExcel.AddColumn(Formula, true, '', true, false, false, '', rExcel."Cell Type"::Number);
    end;
}
