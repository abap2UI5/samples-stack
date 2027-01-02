CLASS ltcl_history DEFINITION DEFERRED.
CLASS z2ui5_cl_smps_app_014 DEFINITION LOCAL FRIENDS ltcl_history.

CLASS ltcl_history DEFINITION FINAL
  FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    METHODS short_history_as_it_is FOR TESTING.
    METHODS long_history_starts_with_user FOR TESTING.

    "! questions and answers taking turns, the last one a question
    METHODS app_get
      IMPORTING
        questions     TYPE i
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_smps_app_014.

ENDCLASS.


CLASS ltcl_history IMPLEMENTATION.

  METHOD app_get.

    result = NEW #( ).
    DO questions TIMES.
      IF sy-index > 1.
        INSERT VALUE #( role    = z2ui5_if_smps_llm=>cs_role-assistant
                        content = |answer { sy-index - 1 }| ) INTO TABLE result->t_history.
      ENDIF.
      INSERT VALUE #( role    = z2ui5_if_smps_llm=>cs_role-user
                      content = |question { sy-index }| ) INTO TABLE result->t_history.
    ENDDO.

  ENDMETHOD.


  METHOD short_history_as_it_is.

    DATA(app) = app_get( 3 ).

    cl_abap_unit_assert=>assert_equals( exp = app->t_history
                                        act = app->history_to_send( ) ).

  ENDMETHOD.


  METHOD long_history_starts_with_user.

    " the eleventh question makes 21 messages - the newest 20 of them start
    " with the first answer, and the Messages API refuses that with a 400
    DATA(app) = app_get( 11 ).
    DATA(messages) = app->history_to_send( ).

    cl_abap_unit_assert=>assert_equals( exp = 19
                                        act = lines( messages ) ).
    cl_abap_unit_assert=>assert_equals( exp = `question 2`
                                        act = messages[ 1 ]-content ).
    cl_abap_unit_assert=>assert_equals( exp = `question 11`
                                        act = messages[ 19 ]-content ).

  ENDMETHOD.

ENDCLASS.
