" @keywords eml rap crud travel manage popup objectstatus
" @summary 01-04 plus EXECUTE and COMMIT ENTITIES RESPONSE OF
"! <p class="shorttext synchronized">RAP - Manage Travels, the Complete App</p>
"! A WHOLE APP, not a single snippet. Read, create, update, delete and both
"! actions of the business object in one screen, with the message handling and
"! the create popup a real app needs - roughly three times the size of samples
"! 01-04. If EML is new to you, read those first.
"!
"! What it adds beyond them is the action call and the save with a response:
"!
"!     MODIFY ENTITIES OF z2ui5_r_smps_trv
"!       ENTITY travel
"!         EXECUTE acceptTravel FROM VALUE #( ( travelid = travel_id ) )
"!       FAILED DATA(s_failed)
"!       REPORTED DATA(s_reported).
"!
"!     COMMIT ENTITIES RESPONSE OF z2ui5_r_smps_trv
"!       FAILED DATA(s_failed_commit)
"!       REPORTED DATA(s_reported_commit).
CLASS z2ui5_cl_smps_app_005 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    TYPES:
      BEGIN OF ty_s_travel,
        travel_id      TYPE string,
        customer_id    TYPE string,
        begin_date     TYPE string,
        end_date       TYPE string,
        total_price    TYPE string,
        overall_status TYPE string,
        status_state   TYPE string,
        description    TYPE string,
      END OF ty_s_travel.
    DATA t_travels TYPE STANDARD TABLE OF ty_s_travel WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_create,
        agency_id   TYPE string,
        customer_id TYPE string,
        begin_date  TYPE string,
        end_date    TYPE string,
        booking_fee TYPE string,
        currency    TYPE string,
        description TYPE string,
      END OF ty_s_create.
    DATA s_create TYPE ty_s_create.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS view_display.
    METHODS on_event_generate.
    METHODS on_event_create.
    METHODS on_event_save.
    METHODS on_event_accept.
    METHODS on_event_reject.
    METHODS on_event_delete.
    METHODS on_event.
    METHODS popup_create_display.
    METHODS data_read.

    "! the message box for a MODIFY that came back with FAILED
    METHODS failure_display
      IMPORTING
        failed   TYPE any
        reported TYPE any.

    METHODS data_save
      RETURNING
        VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_smps_app_005 IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

    me->client = client.
    IF client->check_on_init( ).
      data_read( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA(view) = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc` ).
    DATA(page) = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - EML - 05 Manage Travels`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    DATA(table) = page->ele( `Table`
        )->a( n = `items`      v = client->_bind( t_travels )
        )->a( n = `noDataText` v = `No travels yet - press Reset Demo Data for three, or Create your own` ).
    table->ele( `headerToolbar`
        )->ele( `Toolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Travels (Z2UI5_R_SMPS_TRV)`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `CREATE` )
                )->a( n = `text`  v = `Create`
                )->a( n = `icon`  v = `sap-icon://add`
                )->a( n = `type`  v = `Emphasized`
            )->tag( `Button`
                )->a( n = `press`   v = client->_event( `GENERATE` )
                )->a( n = `text`    v = `Reset Demo Data`
                )->a( n = `tooltip` v = `Deletes every travel, then creates the three demo travels again`
            )->tag( `Button`
                )->a( n = `press`   v = client->_event( `REFRESH` )
                )->a( n = `icon`    v = `sap-icon://refresh`
                )->a( n = `tooltip` v = `Refresh` ).

    table->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `ID`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Customer`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Begin Date`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `End Date`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Total Price`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Status`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Description`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Actions` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `Text`
                    )->a( n = `text` v = `{TRAVEL_ID}`
                )->tag( `Text`
                    )->a( n = `text` v = `{CUSTOMER_ID}`
                )->tag( `Text`
                    )->a( n = `text` v = `{BEGIN_DATE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{END_DATE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{TOTAL_PRICE}`
                )->ele( `ObjectStatus`
                    )->a( n = `state` v = `{STATUS_STATE}`
                    )->a( n = `text`  v = `{OVERALL_STATUS}`
                )->end(
                )->tag( `Input`
                    )->a( n = `maxLength` v = `60`
                    )->a( n = `value`     v = `{DESCRIPTION}`
                )->ele( `HBox`
                    )->tag( `Button`
                        )->a( n = `press`   v = client->_event( val = `SAVE` arg = `${TRAVEL_ID}` )
                        )->a( n = `icon`    v = `sap-icon://save`
                        )->a( n = `tooltip` v = `Save Description`
                    )->tag( `Button`
                        )->a( n = `press`   v = client->_event( val = `ACCEPT` arg = `${TRAVEL_ID}` )
                        )->a( n = `icon`    v = `sap-icon://accept`
                        )->a( n = `tooltip` v = `Accept Travel`
                    )->tag( `Button`
                        )->a( n = `press`   v = client->_event( val = `REJECT` arg = `${TRAVEL_ID}` )
                        )->a( n = `icon`    v = `sap-icon://decline`
                        )->a( n = `tooltip` v = `Reject Travel`
                    )->tag( `Button`
                        )->a( n = `press`   v = client->_event( val = `DELETE` arg = `${TRAVEL_ID}` )
                        )->a( n = `icon`    v = `sap-icon://delete`
                        )->a( n = `tooltip` v = `Delete Travel` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.

    CASE client->get_event( ).
      WHEN `REFRESH`.
        data_read( ).
      WHEN `GENERATE`.
        on_event_generate( ).
      WHEN `CREATE`.
        " the popup opens on a set that passes both validations, so Create
        " goes through on the first press - see z2ui5_cl_smps_app_002, which
        " also explains why the end date needs the CONV d( )
        DATA(today) = cl_abap_context_info=>get_system_date( ).
        DATA(end_date) = CONV d( today + 14 ).

        s_create = VALUE #( agency_id   = `070001`
                            customer_id = `000001`
                            begin_date  = |{ today }|
                            end_date    = |{ end_date }|
                            booking_fee = `20.00`
                            currency    = `EUR`
                            description = `New travel created from sample 05` ).
        popup_create_display( ).
      WHEN `POPUP_CREATE_CONFIRM`.
        on_event_create( ).
      WHEN `SAVE`.
        on_event_save( ).
      WHEN `ACCEPT`.
        on_event_accept( ).
      WHEN `REJECT`.
        on_event_reject( ).
      WHEN `DELETE`.
        on_event_delete( ).
    ENDCASE.

  ENDMETHOD.


  METHOD on_event_generate.

    " the demo data lives with the business object it belongs to, so every
    " app and the ADT console application create exactly the same set
    client->message_toast_display( z2ui5_cl_smps_data_trv=>data_reset( ) ).
    data_read( ).

  ENDMETHOD.


  METHOD on_event_create.

    " the fee is free text in the popup and an amount in the business object:
    " `20,00` or `abc` would end the roundtrip with CX_SY_CONVERSION_NO_NUMBER
    " in the VALUE below - converted here first, it is a message instead
    DATA booking_fee TYPE z2ui5_t_smps_trv-booking_fee.
    TRY.
        booking_fee = s_create-booking_fee.
      CATCH cx_sy_conversion_error.
        client->message_box_display( text = |Booking fee '{ s_create-booking_fee }' is not a number - write it like 20.00|
                                     type = `error` ).
        RETURN.
    ENDTRY.

    " a DatePicker hands over what was typed even when it is no date, and the
    " move into a date field checks nothing: `abc` sorts behind every date, so
    " as end date it gets past the comparison in validateDates. The day number
    " of a text that is no date is 0. An empty date is left to validateDates
    LOOP AT VALUE string_table( ( s_create-begin_date ) ( s_create-end_date ) ) INTO DATA(date) WHERE table_line IS NOT INITIAL.
      IF CONV i( CONV d( date ) ) = 0.
        client->message_box_display( text = |'{ date }' is not a date|
                                     type = `error` ).
        RETURN.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF z2ui5_r_smps_trv
      ENTITY travel
        CREATE FIELDS ( agencyid customerid begindate enddate bookingfee currencycode description )
        WITH VALUE #( ( %cid         = `CREATE_TRAVEL_1`
                        agencyid     = s_create-agency_id
                        customerid   = s_create-customer_id
                        begindate    = s_create-begin_date
                        enddate      = s_create-end_date
                        bookingfee   = booking_fee
                        currencycode = s_create-currency
                        description  = s_create-description ) )
      MAPPED DATA(s_mapped)
      FAILED DATA(s_failed)
      REPORTED DATA(s_reported).

    IF s_failed-travel IS NOT INITIAL.

      ROLLBACK ENTITIES.
      failure_display( failed   = s_failed-travel
                       reported = s_reported-travel ).
      RETURN.

    ENDIF.

    IF data_save( ).

      " the travel is saved by now - read the key early numbering drew with
      " OPTIONAL, so a MAPPED without the row costs the id in the toast and
      " not a CX_SY_ITAB_LINE_NOT_FOUND dump after a successful save
      DATA(s_new) = VALUE #( s_mapped-travel[ 1 ] OPTIONAL ).
      client->popup_destroy( ).
      data_read( ).
      client->message_toast_display( COND #( WHEN s_new IS INITIAL
                                             THEN `Travel created`
                                             ELSE |Travel { s_new-travelid ALPHA = OUT } created| ) ).

    ENDIF.

  ENDMETHOD.


  METHOD on_event_save.

    " OPTIONAL: the id comes from the client, and the row it names may be
    " gone from the list by now - a table expression without it raises
    " CX_SY_ITAB_LINE_NOT_FOUND and dumps
    DATA(travel_id) = client->get_event_arg( ).
    DATA(s_travel) = VALUE #( t_travels[ travel_id = travel_id ] OPTIONAL ).
    IF s_travel IS INITIAL.
      client->message_toast_display( `Travel not found - press refresh` ).
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF z2ui5_r_smps_trv
      ENTITY travel
        UPDATE FIELDS ( description )
        WITH VALUE #( ( travelid    = travel_id
                        description = s_travel-description ) )
      FAILED DATA(s_failed)
      REPORTED DATA(s_reported).

    IF s_failed-travel IS NOT INITIAL.

      ROLLBACK ENTITIES.
      failure_display( failed   = s_failed-travel
                       reported = s_reported-travel ).
      RETURN.

    ENDIF.

    IF data_save( ).

      " the list is not read again: the row shows what was just saved, and a
      " read would throw away what is typed but not saved in the other rows
      client->message_toast_display( |Travel { travel_id } updated| ).

    ENDIF.

  ENDMETHOD.


  METHOD on_event_accept.

    DATA(travel_id) = client->get_event_arg( ).

    MODIFY ENTITIES OF z2ui5_r_smps_trv
      ENTITY travel
        EXECUTE acceptTravel FROM VALUE #( ( travelid = travel_id ) )
      FAILED DATA(s_failed)
      REPORTED DATA(s_reported).

    IF s_failed-travel IS NOT INITIAL.

      ROLLBACK ENTITIES.
      failure_display( failed   = s_failed-travel
                       reported = s_reported-travel ).
      RETURN.

    ENDIF.

    IF data_save( ).

      data_read( ).
      client->message_toast_display( |Travel { travel_id } accepted| ).

    ENDIF.

  ENDMETHOD.


  METHOD on_event_reject.

    DATA(travel_id) = client->get_event_arg( ).

    MODIFY ENTITIES OF z2ui5_r_smps_trv
      ENTITY travel
        EXECUTE rejectTravel FROM VALUE #( ( travelid = travel_id ) )
      FAILED DATA(s_failed)
      REPORTED DATA(s_reported).

    IF s_failed-travel IS NOT INITIAL.

      ROLLBACK ENTITIES.
      failure_display( failed   = s_failed-travel
                       reported = s_reported-travel ).
      RETURN.

    ENDIF.

    IF data_save( ).

      data_read( ).
      client->message_toast_display( |Travel { travel_id } rejected| ).

    ENDIF.

  ENDMETHOD.


  METHOD on_event_delete.

    DATA(travel_id) = client->get_event_arg( ).

    MODIFY ENTITIES OF z2ui5_r_smps_trv
      ENTITY travel
        DELETE FROM VALUE #( ( travelid = travel_id ) )
      FAILED DATA(s_failed)
      REPORTED DATA(s_reported).

    IF s_failed-travel IS NOT INITIAL.

      ROLLBACK ENTITIES.
      failure_display( failed   = s_failed-travel
                       reported = s_reported-travel ).
      RETURN.

    ENDIF.

    IF data_save( ).

      data_read( ).
      client->message_toast_display( |Travel { travel_id } deleted| ).

    ENDIF.

  ENDMETHOD.


  METHOD data_read.

    SELECT FROM z2ui5_r_smps_trv                        "#EC CI_NOWHERE
      FIELDS TravelId,
             CustomerId,
             BeginDate,
             EndDate,
             TotalPrice,
             CurrencyCode,
             OverallStatus,
             Description
      ORDER BY TravelId DESCENDING
      INTO TABLE @DATA(t_result) UP TO 20 ROWS.

    t_travels = VALUE #( FOR s_result IN t_result
        ( travel_id      = |{ s_result-travelid ALPHA = OUT }|
          customer_id    = |{ s_result-customerid ALPHA = OUT }|
          begin_date     = |{ s_result-begindate DATE = ISO }|
          end_date       = |{ s_result-enddate DATE = ISO }|
          total_price    = |{ s_result-totalprice } { s_result-currencycode }|
          overall_status = z2ui5_cl_smps_context=>status_get_text( s_result-overallstatus )
          status_state   = z2ui5_cl_smps_context=>status_get_state( s_result-overallstatus )
          description    = |{ s_result-description }| ) ).

  ENDMETHOD.


  METHOD failure_display.

    " REPORTED has the messages of the business object. A travel somebody else
    " deleted since the list was read carries none - the reason, entity not
    " found, is in FAILED alone, and the message box reads that one as well
    IF reported IS INITIAL.
      client->message_box_display( text = failed type = `error` ).
    ELSE.
      client->message_box_display( text = reported type = `error` ).
    ENDIF.

  ENDMETHOD.


  METHOD data_save.

    COMMIT ENTITIES RESPONSE OF z2ui5_r_smps_trv
      FAILED DATA(s_failed)
      REPORTED DATA(s_reported).

    IF s_failed IS INITIAL.
      result = abap_true.

    ELSE.
      ROLLBACK ENTITIES.
      client->message_box_display( text = s_reported-travel type = `error` ).
    ENDIF.

  ENDMETHOD.


  METHOD popup_create_display.

    " maxLength is the length of the field behind each input: the form works
    " with strings, and the move into the shorter field cuts without a word
    DATA(popup) = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`
            )->a( n = `xmlns:form` v = `sap.ui.layout.form` ).
    DATA(dialog) = popup->ele( `Dialog`
        )->a( n = `title`        v = `Create Travel`
        )->a( n = `contentWidth` v = `30rem` ).

    dialog->ele( n = `SimpleForm` ns = `form`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
            )->tag( `Label`
                )->a( n = `text` v = `Agency ID`
            )->tag( `Input`
                )->a( n = `maxLength`   v = `6`
                )->a( n = `placeholder` v = `e.g. 70001`
                )->a( n = `value`       v = client->_bind( s_create-agency_id )
            )->tag( `Label`
                )->a( n = `text` v = `Customer ID`
            )->tag( `Input`
                )->a( n = `maxLength`   v = `6`
                )->a( n = `placeholder` v = `e.g. 1`
                )->a( n = `value`       v = client->_bind( s_create-customer_id )
            )->tag( `Label`
                )->a( n = `text` v = `Begin Date`
            )->tag( `DatePicker`
                )->a( n = `value`       v = client->_bind( s_create-begin_date )
                )->a( n = `valueFormat` v = `yyyyMMdd`
            )->tag( `Label`
                )->a( n = `text` v = `End Date`
            )->tag( `DatePicker`
                )->a( n = `value`       v = client->_bind( s_create-end_date )
                )->a( n = `valueFormat` v = `yyyyMMdd`
            )->tag( `Label`
                )->a( n = `text` v = `Booking Fee`
            )->tag( `Input`
                )->a( n = `placeholder` v = `e.g. 10.50`
                )->a( n = `value`       v = client->_bind( s_create-booking_fee )
            )->tag( `Label`
                )->a( n = `text` v = `Currency`
            )->tag( `Input`
                )->a( n = `maxLength` v = `5`
                )->a( n = `value`     v = client->_bind( s_create-currency )
            )->tag( `Label`
                )->a( n = `text` v = `Description`
            )->tag( `Input`
                )->a( n = `maxLength` v = `60`
                )->a( n = `value`     v = client->_bind( s_create-description ) ).

    dialog->ele( `beginButton`
        )->tag( `Button`
            )->a( n = `press` v = client->_event( `POPUP_CREATE_CONFIRM` )
            )->a( n = `text`  v = `Create`
            )->a( n = `type`  v = `Emphasized` ).
    dialog->ele( `endButton`
        )->tag( `Button`
            )->a( n = `press` v = client->follow_up_action( val = client->cs_event-popup_close )
            )->a( n = `text`  v = `Cancel` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
