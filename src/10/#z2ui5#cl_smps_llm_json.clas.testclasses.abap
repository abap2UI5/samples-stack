CLASS ltcl_string_escape DEFINITION FINAL
  FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    METHODS quote_and_backslash FOR TESTING.
    METHODS line_breaks_and_tab FOR TESTING.
    METHODS other_control_characters FOR TESTING.
    METHODS plain_text_unchanged FOR TESTING.
    METHODS round_trip FOR TESTING.

ENDCLASS.


CLASS ltcl_string_escape IMPLEMENTATION.

  METHOD quote_and_backslash.

    cl_abap_unit_assert=>assert_equals(
        exp = `say \"hi\" to C:\\temp`
        act = /z2ui5/cl_smps_llm_json=>string_escape( `say "hi" to C:\temp` ) ).

  ENDMETHOD.


  METHOD line_breaks_and_tab.

    cl_abap_unit_assert=>assert_equals(
        exp = `a\nb\r\nc\td`
        act = /z2ui5/cl_smps_llm_json=>string_escape( |a\nb\r\nc\td| ) ).

  ENDMETHOD.


  METHOD other_control_characters.

    " raw below U+0020 is a 400 from the provider - each one is written as
    " \u00XX, and the text around it stays as it was
    DATA text TYPE string.
    text = `page` && cl_abap_char_utilities=>form_feed &&
                 `next` && cl_abap_char_utilities=>vertical_tab &&
                 `line` && cl_abap_char_utilities=>backspace && `end`.

    cl_abap_unit_assert=>assert_equals(
        exp = `page\u000Cnext\u000Bline\u0008end`
        act = /z2ui5/cl_smps_llm_json=>string_escape( text ) ).

  ENDMETHOD.


  METHOD plain_text_unchanged.

    cl_abap_unit_assert=>assert_equals(
        exp = `Revenue 2025: 1,250.00 EUR - {region} / 100%`
        act = /z2ui5/cl_smps_llm_json=>string_escape( `Revenue 2025: 1,250.00 EUR - {region} / 100%` ) ).

  ENDMETHOD.


  METHOD round_trip.

    " what string_escape( ) writes, get_string( ) reads back unchanged
    DATA text TYPE string.
    DATA json TYPE string.
    DATA temp1 TYPE string_table.
    text = |a "quoted" C:\\path\nnext line|.
    json = |\{"text":"{ /z2ui5/cl_smps_llm_json=>string_escape( text ) }"\}|.

    CLEAR temp1.
    INSERT `text` INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals(
        exp = text
        act = /z2ui5/cl_smps_llm_json=>get_string( json = json
                                                  path = temp1 ) ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_get_string DEFINITION FINAL
  FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    METHODS answer_behind_thinking FOR TESTING.
    METHODS null_is_empty FOR TESTING.
    METHODS unicode_escapes FOR TESTING.
    METHODS unicode_unreadable FOR TESTING.

    METHODS text_read
      IMPORTING
        escaped       TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS ltcl_get_string IMPLEMENTATION.

  METHOD answer_behind_thinking.

    " a key-like text inside a value does not match, a later block does
    DATA json TYPE string.
    DATA temp3 TYPE string_table.
    json = `{"content":[{"type":"thinking","thinking":"the \"text\": key"},{"type":"text","text":"Hello"}]}`.

    CLEAR temp3.
    INSERT `content` INTO TABLE temp3.
    INSERT `text` INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals(
        exp = `Hello`
        act = /z2ui5/cl_smps_llm_json=>get_string( json = json
                                                  path = temp3 ) ).

  ENDMETHOD.


  METHOD null_is_empty.

    DATA json TYPE string.
    DATA temp5 TYPE string_table.
    json = `{"choices":[{"message":{"content":null,"refusal":"no"}}]}`.

    CLEAR temp5.
    INSERT `choices` INTO TABLE temp5.
    INSERT `message` INTO TABLE temp5.
    INSERT `content` INTO TABLE temp5.
    cl_abap_unit_assert=>assert_initial(
        /z2ui5/cl_smps_llm_json=>get_string( json = json
                                            path = temp5 ) ).

  ENDMETHOD.


  METHOD unicode_escapes.
    DATA umlaut TYPE string.

    cl_abap_unit_assert=>assert_equals( exp = `5 <b> & "more"`
                                        act = text_read( `5\u0020\u003cb\u003E \u0026 \u0022more\u0022` ) ).

    " beyond ASCII each escape is one character: a small u with
    " diaeresis, whose upper case is the capital one
    umlaut = text_read( `\u00fc` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = strlen( umlaut ) ).
    cl_abap_unit_assert=>assert_equals( exp = text_read( `\u00DC` )
                                        act = to_upper( umlaut ) ).

    " an emoji is two escapes, one per UTF-16 half
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = strlen( text_read( `\uD83D\uDE00` ) ) ).

  ENDMETHOD.


  METHOD unicode_unreadable.

    " a control character and a broken escape stay as they came
    cl_abap_unit_assert=>assert_equals( exp = `a\u001Bb\u00zzc`
                                        act = text_read( `a\u001Bb\u00zzc` ) ).

  ENDMETHOD.


  METHOD text_read.

    DATA temp7 TYPE string_table.
    CLEAR temp7.
    INSERT `text` INTO TABLE temp7.
    result = /z2ui5/cl_smps_llm_json=>get_string( json = |\{"text":"{ escaped }"\}|
                                                 path = temp7 ).

  ENDMETHOD.

ENDCLASS.
