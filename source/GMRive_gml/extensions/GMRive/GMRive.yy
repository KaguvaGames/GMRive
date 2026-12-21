{
  "$GMExtension": "",
  "%Name": "GMRive",
  "androidactivityinject": null,
  "androidclassname": "GMRive",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "Kaguva Games",
  "classname": "GMRive",
  "copyToTargets": -1,
  "description": "Plays Rive animations and state machines (.riv). Not made or endorsed by Rive",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMRive.ext",
      "final": "",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "____rive_set_listener",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_set_listener",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____rive_set_listener",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____rive_set_graphics",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_set_graphics",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____rive_set_graphics",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_init",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} folder\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__rive_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_get_runtime_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__rive_get_runtime_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_get_runtime_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_get_renderer",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__rive_get_renderer",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_get_renderer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__rive_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____rive_file_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_file_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____rive_file_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_file_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} file\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_file_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_file_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_file_get_state",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} file\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_file_get_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_file_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_file_describe",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} file\n@returns {String}",
          "externalName": "__EXT_NATIVE____rive_file_describe",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_file_describe",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____rive_file_set_asset",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_file_set_asset",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____rive_file_set_asset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_create",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} file\n@param {String} artboard\n@param {String} state_machine\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_create_animation",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} file\n@param {String} artboard\n@param {String} animation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_create_animation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_create_animation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_advance",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_advance",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_advance",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_picture",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_picture",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_picture",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_get_width",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_get_width",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_get_width",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_get_height",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_get_height",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_get_height",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_set_size",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_set_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_set_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_reset_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_reset_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_reset_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_input_set",
          "argCount": 4,
          "args": [
            2,
            1,
            1,
            2
          ],
          "documentation": "@param {Real} player\n@param {String} name\n@param {String} path\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_input_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_input_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_input_get",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} name\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_input_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_input_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_input_type",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} name\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_input_type",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_input_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_pointer",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} pointer\n@param {Real} x\n@param {Real} y\n@param {Real} id\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_pointer",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_pointer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_hit_test",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_hit_test",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_hit_test",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_text_set",
          "argCount": 4,
          "args": [
            2,
            1,
            1,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} name\n@param {String} path\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_text_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_text_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_text_get",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} name\n@param {String} path\n@returns {String}",
          "externalName": "__EXT_NATIVE____rive_player_text_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_text_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_node_set",
          "argCount": 4,
          "args": [
            2,
            1,
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {String} name\n@param {Real} what\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_node_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_node_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_node_get",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} player\n@param {String} name\n@param {Real} what\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_node_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_node_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_apply_animation",
          "argCount": 4,
          "args": [
            2,
            1,
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {String} animation\n@param {Real} time\n@param {Real} mix\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_apply_animation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_apply_animation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_get_time",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_get_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_get_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_set_time",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_set_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_set_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_bind",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} view_model\n@param {String} instance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_bind",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_bind",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "rive_player_data_type",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__rive_player_data_type",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "rive_player_data_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_data_set_number",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} player\n@param {String} path\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_data_set_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_data_set_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_data_set_text",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} path\n@param {String} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_data_set_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_data_set_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_data_get_number",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_data_get_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_data_get_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_data_get_text",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} path\n@returns {String}",
          "externalName": "__EXT_NATIVE____rive_player_data_get_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_data_get_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____rive_player_data_set_image",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_data_set_image",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____rive_player_data_set_image",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_player_data_watch",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} player\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_player_data_watch",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_player_data_watch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_draw_begin",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} height\n@param {Real} color\n@param {Real} alpha\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_draw_begin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_draw_begin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_draw_player",
          "argCount": 11,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} xx\n@param {Real} xy\n@param {Real} yx\n@param {Real} yy\n@param {Real} tx\n@param {Real} ty\n@param {Real} clip_x\n@param {Real} clip_y\n@param {Real} clip_width\n@param {Real} clip_height\n@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_draw_player",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_draw_player",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__rive_draw_end",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____rive_draw_end",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__rive_draw_end",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRive_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRive_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRive_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRive_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRive_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRive_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMRive.js",
          "name": "GMRive.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMRive.dll",
          "name": "GMRive.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRive.dylib",
          "name": "libGMRive.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRive.so",
          "name": "libGMRive.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Metal.framework",
      "embed": 0,
      "name": "Metal.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "CoreVideo.framework",
      "embed": 0,
      "name": "CoreVideo.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "IOSurface.framework",
      "embed": 0,
      "name": "IOSurface.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "QuartzCore.framework",
      "embed": 0,
      "name": "QuartzCore.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "OpenGLES.framework",
      "embed": 0,
      "name": "OpenGLES.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "CoreText.framework",
      "embed": 0,
      "name": "CoreText.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "CoreGraphics.framework",
      "embed": 0,
      "name": "CoreGraphics.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "ImageIO.framework",
      "embed": 0,
      "name": "ImageIO.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMRive.xcframework",
      "embed": 0,
      "name": "GMRive.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMRive",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMRive",
    "path": "folders/GMRive.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}