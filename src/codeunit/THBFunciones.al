codeunit 50000 "THB Funciones"
{

    [EventSubscriber(ObjectType::codeunit, 1221, 'OnFillExportBufferOnBeforeInsertPaymentExportData', '', false, false)]
    local procedure OnFillExportBufferOnBeforeInsertPaymentExportData_C1221(var PaymentExportData: Record "Payment Export Data")
    begin
        PaymentExportData."SEPA Batch Booking" := true;
    end;

    [EventSubscriber(ObjectType::codeunit, 1222, 'OnCreateTempJnlLinesOnBeforeTempGenJnlLineInsert', '', false, false)]
    local procedure OnCreateTempJnlLinesOnBeforeTempGenJnlLineInsert_C1222(var TempGenJnlLine: Record "Gen. Journal Line"; CarteraDoc: Record "Cartera Doc.")
    var
        PaymentOrder: Record "Payment Order";
        Text001: Label 'Pago factura %1';
    begin
        //$001-
        if PaymentOrder.Get(CarteraDoc."Bill Gr./Pmt. Order No.") then
            TempGenJnlLine."Posting Date" := PaymentOrder."Posting Date";
        //$001+
        //2001-
        CarteraDoc.CALCFIELDS("QHTExternal Doc. No.");
        TempGenJnlLine.Description := STRSUBSTNO(Text001, CarteraDoc."QHTExternal Doc. No.");
        //2001+
    end;

    [EventSubscriber(ObjectType::codeunit, 7000005, 'OnSplitPurchInvOnCreateBillsOnBeforePostGenJnlLine', '', false, false)]
    local procedure OnSplitPurchInvOnCreateBillsOnBeforePostGenJnlLine_C7000005(var GenJournalLine: Record "Gen. Journal Line"; PurchaseHeader: Record "Purchase Header")
    var
        Vendor: Record Vendor;
        Text7000100: Label 'Efecto %1/%2 %3';
    begin
        //-001
        Vendor.GET(purchaseHeader."Pay-to Vendor No.");
        //+001
        GenJournalLine.Description :=
            //-001
            COPYSTR(STRSUBSTNO(Text7000100, GenJournalLine."External Document No.", GenJournalLine."Document No.", Vendor.Name),
            1,
            MAXSTRLEN(GenJournalLine.Description));
        //+001
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforeCheckAndUpdate', '', false, false)]
    local procedure PurchPostOnBeforeCheckAndUpdateFechas(var PurchaseHeader: Record "Purchase Header"; var ModifyHeader: Boolean)
    begin
        ComprobarFechas(PurchaseHeader);
        ComprobarRecuentoCerrado(PurchaseHeader);
    end;

    [EventSubscriber(ObjectType::Table, 27, 'OnBeforeOnInsert', '', false, false)]
    local procedure OnBeforeOnInsert_T27(var Item: Record Item)
    begin
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.') THEN
            ERROR('No se pueden modificar los productos desde aquí, consulte con el departamento de compras');
    end;

    [EventSubscriber(ObjectType::Table, 27, 'OnModifyOnBeforePlanningAssignmentItemChange', '', false, false)]
    local procedure OnBeforeOnModify_T27(var Item: Record Item)
    begin
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.') THEN
            ERROR('No se pueden modificar los productos desde aquí, consulte con el departamento de compras');
    end;

    [EventSubscriber(ObjectType::Table, 27, 'OnBeforeOnDelete', '', false, false)]
    local procedure OnBeforeOnDelete_T27(var Item: Record Item)
    begin
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.') THEN
            ERROR('No se pueden modificar los productos desde aquí, consulte con el departamento de compras');
    end;

    [EventSubscriber(ObjectType::Table, 27, 'OnBeforeRenameEvent', '', false, false)]
    local procedure OnBeforeRename_T27()
    begin
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.')
  THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
    end;

    [EventSubscriber(ObjectType::Table, 39, 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert_T39(var Rec: Record "Purchase Line"; RunTrigger: Boolean)
    begin
        if RunTrigger then begin
            //THB-030326-IFF
            IF (Rec."Document Type" = Rec."Document Type"::Invoice) AND (Rec.Type = Rec.Type::Item) AND (Rec."Receipt No." = '') THEN ERROR('No se pueden introducir productos en las facturas, introduzca un albarán de compra.');
            IF (Rec."Document Type" = Rec."Document Type"::"Credit Memo") AND (Rec.Type = Rec.Type::Item) AND (Rec."Receipt No." = '') THEN ERROR('No se pueden introducir productos en los abonos, introduzca un abono de compra.');
            IF (Rec."Document Type" = Rec."Document Type"::Order) AND (Rec.Type = Rec.Type::"G/L Account") THEN ERROR('No se pueden introducir líneas de cuenta en los albaranes.');
            // FIN THB-030326-IFF
        end;
    end;

    [EventSubscriber(ObjectType::Table, 39, 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModify_T39(var Rec: Record "Purchase Line"; RunTrigger: Boolean)
    begin
        if RunTrigger then begin
            //THB-030326-IFF
            IF Rec."Receipt No." <> '' THEN ERROR('No se pueden modificar las líneas que vienen de albaranes, modifique el albarán.');
            //FIN THB-030326-IFF
        end;
    end;

    [EventSubscriber(ObjectType::Table, 99, 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert_T99(var Rec: Record "Item Vendor"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.') AND (COMPANYNAME <> 'INMOBILIARIA AGAR, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    [EventSubscriber(ObjectType::Table, 99, 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModify_T99(var Rec: Record "Item Vendor"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.') AND (COMPANYNAME <> 'INMOBILIARIA AGAR, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    [EventSubscriber(ObjectType::Table, 99, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete_T99(var Rec: Record "Item Vendor"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.') AND (COMPANYNAME <> 'INMOBILIARIA AGAR, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    [EventSubscriber(ObjectType::Table, 99, 'OnBeforeRenameEvent', '', false, false)]
    local procedure OnBeforeRename_T99(var Rec: Record "Item Vendor"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.') AND (COMPANYNAME <> 'INMOBILIARIA AGAR, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    [EventSubscriber(ObjectType::Table, 204, 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert_T204(var Rec: Record "Unit of Measure"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    [EventSubscriber(ObjectType::Table, 204, 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModify_T204(var Rec: Record "Unit of Measure"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    [EventSubscriber(ObjectType::Table, 204, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete_T204(var Rec: Record "Unit of Measure"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    [EventSubscriber(ObjectType::Table, 204, 'OnBeforeRenameEvent', '', false, false)]
    local procedure OnBeforeRename_T204(var Rec: Record "Unit of Measure"; RunTrigger: Boolean)
    begin
        //THB-030226-IFF
        IF (COMPANYNAME <> 'THB Gestión') AND (COMPANYNAME <> 'INV. TUR. PLAYA BLANCA, S.L.') AND (COMPANYNAME <> 'HOTEL ROYAL PLAYABLANCA, S.L.U') AND (COMPANYNAME <> 'INVER. FINAN. PONENT, S.A.')
          THEN
            ERROR('No puede introducir nuevos precios, consulte con el departamento de compras');
        //FIN THB-030226-IFF
    end;

    // THB-OC-26022. Fecha de emision ("Document Date") posterior a la fecha de registro en compras.
    // THB-BC-PER (CEI, codeunit "THB Funciones") ya lo comprueba en OnBeforePostPurchaseDoc, como en
    // BC13, pero se escapaban documentos por dos sitios:
    //  - Ese evento salta ANTES de que "Registrar en lote" sustituya la fecha de registro: Purch.-Post
    //    (ValidatePostingAndDocumentDate) asigna "Posting Date" sin Validate, asi que con "Reemplazar
    //    fecha registro" y sin "Reemplazar fecha documento" la fecha de emision queda posterior.
    //    En BC13 hay facturas registradas asi (p.ej. emision en 2325 y registro en 2024).
    //  - Solo mira las facturas: abonos y pedidos/devoluciones facturados no se comprobaban.
    // Aqui se comprueba en OnBeforeCheckAndUpdate, que salta despues de esa sustitucion, con las fechas
    // definitivas del registro, para todo documento que genere factura o abono (incluida la vista previa).
    // El mismo agujero tenia la comprobacion de CEI "fecha de registro posterior a hoy" (err003), que
    // tambien se repite aqui con la fecha definitiva y para los mismos documentos.
    local procedure ComprobarFechas(PurchaseHeader: Record "Purchase Header")
    var
        FechaEmisionPosteriorErr: Label 'No se puede registrar el documento de compra %1 %2 porque la %3 (%4) es posterior a la %5 (%6). Corrija las fechas antes de registrar.', Comment = '%1 = Document Type, %2 = Document No., %3 = Document Date caption, %4 = Document Date, %5 = Posting Date caption, %6 = Posting Date';
        FechaRegistroFuturaErr: Label 'No se puede registrar el documento de compra %1 %2 porque la %3 (%4) es posterior a hoy (%5). Corrija la fecha antes de registrar.', Comment = '%1 = Document Type, %2 = Document No., %3 = Posting Date caption, %4 = Posting Date, %5 = Today';
    begin
        if not GeneraFacturaOAbono(PurchaseHeader) then
            exit;

        if PurchaseHeader."Posting Date" > Today() then
            Error(FechaRegistroFuturaErr,
                PurchaseHeader."Document Type", PurchaseHeader."No.",
                PurchaseHeader.FieldCaption("Posting Date"), PurchaseHeader."Posting Date", Today());

        if PurchaseHeader."Document Date" > PurchaseHeader."Posting Date" then
            Error(FechaEmisionPosteriorErr,
                PurchaseHeader."Document Type", PurchaseHeader."No.",
                PurchaseHeader.FieldCaption("Document Date"), PurchaseHeader."Document Date",
                PurchaseHeader.FieldCaption("Posting Date"), PurchaseHeader."Posting Date");
    end;

    // Facturas y abonos siempre se facturan. Pedidos y devoluciones solo si se registran con "Facturar"
    // (el campo Invoice lo fija el dialogo de registro o el registro en lote antes de Purch.-Post).
    local procedure GeneraFacturaOAbono(PurchaseHeader: Record "Purchase Header"): Boolean
    begin
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Invoice,
            PurchaseHeader."Document Type"::"Credit Memo":
                exit(true);
            PurchaseHeader."Document Type"::Order,
            PurchaseHeader."Document Type"::"Return Order":
                exit(PurchaseHeader.Invoice);
        end;
        exit(false);
    end;

    // THB-OC-26022. Albaranes dentro de un recuento cerrado.
    // QuoHotel - Back Office ya lo intenta ("QHT Before Post Purchase".CheckRecountStatusOrder), pero:
    //  - Busca el primer recuento del almacen con fecha >= registro por la clave (Hotel, Almacen, Estado),
    //    asi que si hay un recuento Abierto posterior (el del mes en curso) lo encuentra antes que el
    //    Cerrado y, con "Permite pedidos con recuento" activado (casi todos los hoteles), no da error.
    //  - Solo mira el almacen de la CABECERA, y las lineas pueden llevar otro ("Almacen en linea pedidos").
    //  - Solo mira pedidos: las devoluciones (envio) tambien mueven stock en un periodo cerrado.
    // Aqui, por cada linea de producto que recibe (pedido) o envia (devolucion), se busca un recuento no
    // abierto (Cerrado o Validado) de su almacen con fecha >= fecha de registro definitiva (tras
    // "Registrar en lote"). Si existe, el stock de ese periodo ya esta cerrado y no se permite registrar.
    // "Deshacer recepcion" no hace falta: QuoHotel lo tiene deshabilitado.
    local procedure ComprobarRecuentoCerrado(PurchaseHeader: Record "Purchase Header")
    var
        PurchaseLine: Record "Purchase Line";
        Recuento: Record "QHT Recuento Cabecera";
        AlmacenesComprobados: List of [Code[10]];
        RecuentoCerradoErr: Label 'No se puede registrar el documento de compra %1 %2 con %3 %4 porque el recuento %5 del almacén %6 con fecha %7 ya está cerrado. Regístrelo con una fecha posterior.', Comment = '%1 = Document Type, %2 = Document No., %3 = Posting Date caption, %4 = Posting Date, %5 = Count No., %6 = Location Code, %7 = Count Date';
    begin
        if not MueveStock(PurchaseHeader) then
            exit;

        PurchaseLine.SetLoadFields("Document Type", "Document No.", Type, "Location Code", "Qty. to Receive", "Return Qty. to Ship");
        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
        PurchaseLine.SetRange(Type, PurchaseLine.Type::Item);
        PurchaseLine.SetFilter("Location Code", '<>%1', '');
        if PurchaseHeader."Document Type" = PurchaseHeader."Document Type"::Order then
            PurchaseLine.SetFilter("Qty. to Receive", '<>%1', 0)
        else
            PurchaseLine.SetFilter("Return Qty. to Ship", '<>%1', 0);
        if not PurchaseLine.FindSet() then
            exit;

        repeat
            if not AlmacenesComprobados.Contains(PurchaseLine."Location Code") then begin
                AlmacenesComprobados.Add(PurchaseLine."Location Code");

                Recuento.Reset();
                Recuento.SetCurrentKey("Cod. Hotel", "Cod. Almacen", "Fecha Recuento", Estado);
                Recuento.SetRange("Cod. Almacen", PurchaseLine."Location Code");
                Recuento.SetFilter("Fecha Recuento", '>=%1', PurchaseHeader."Posting Date");
                Recuento.SetFilter(Estado, '<>%1', Recuento.Estado::Abierto);
                if Recuento.FindLast() then
                    Error(RecuentoCerradoErr,
                        PurchaseHeader."Document Type", PurchaseHeader."No.",
                        PurchaseHeader.FieldCaption("Posting Date"), PurchaseHeader."Posting Date",
                        Recuento."Num. Recuento", Recuento."Cod. Almacen", Recuento."Fecha Recuento");
            end;
        until PurchaseLine.Next() = 0;
    end;

    // Pedidos que se registran con "Recibir" y devoluciones que se registran con "Enviar" (los campos los
    // fija el dialogo de registro o el registro en lote antes de Purch.-Post).
    local procedure MueveStock(PurchaseHeader: Record "Purchase Header"): Boolean
    begin
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Order:
                exit(PurchaseHeader.Receive);
            PurchaseHeader."Document Type"::"Return Order":
                exit(PurchaseHeader.Ship);
        end;
        exit(false);
    end;

}
