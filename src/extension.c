/**
 * Copyright (c) anno Domini nostri Jesu Christi MMXXV John Boehr & contributors
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

#ifdef HAVE_CONFIG_H
#include "config.h"
#endif

#include <stdio.h>
#include <string.h>

#include "Zend/zend_API.h"
#include "Zend/zend_constants.h"
#include "Zend/zend_ini.h"
#include "Zend/zend_modules.h"
#include "Zend/zend_operators.h"
#include "main/php.h"
#include "main/php_ini.h"
#include "ext/standard/info.h"
#include "ext/standard/php_string.h"

#include "php_cmph.h"

ZEND_DECLARE_MODULE_GLOBALS(cmph);

// clang-format off
PHP_INI_BEGIN()
PHP_INI_END()
// clang-format on

static PHP_RINIT_FUNCTION(cmph)
{
#if defined(COMPILE_DL_CMPH) && defined(ZTS)
    ZEND_TSRMLS_CACHE_UPDATE();
#endif

    return SUCCESS;
}

static PHP_RSHUTDOWN_FUNCTION(cmph)
{
    return SUCCESS;
}

const char *CMPH_MOTD = PHP_CMPH_MOTD;

static PHP_MINIT_FUNCTION(cmph)
{
    const int flags = CONST_CS | CONST_PERSISTENT;

    REGISTER_STRING_CONSTANT(PHP_CMPH_NAMESPACE "\\MOTD", (char *) CMPH_MOTD, flags);

    REGISTER_INI_ENTRIES();

    return SUCCESS;
}

static PHP_MSHUTDOWN_FUNCTION(cmph)
{
    UNREGISTER_INI_ENTRIES();

    return SUCCESS;
}

static PHP_MINFO_FUNCTION(cmph)
{
    php_info_print_table_start();
    php_info_print_table_row(2, "Version", PHP_CMPH_VERSION);
    php_info_print_table_row(2, "Released", PHP_CMPH_RELEASE);
    php_info_print_table_row(2, "Authors", PHP_CMPH_AUTHORS);
    php_info_print_table_end();

    DISPLAY_INI_ENTRIES();

    php_info_print_box_start(0);
    PUTS(CMPH_MOTD);
    php_info_print_box_end();
}

static PHP_GINIT_FUNCTION(cmph)
{
#if defined(COMPILE_DL_CMPH) && defined(ZTS)
    ZEND_TSRMLS_CACHE_UPDATE();
#endif
    memset(cmph_globals, 0, sizeof(zend_cmph_globals));
}

static const zend_module_dep cmph_deps[] = {
    {"spl",     NULL, NULL, MODULE_DEP_REQUIRED},
    {"opcache", NULL, NULL, MODULE_DEP_OPTIONAL},
    ZEND_MOD_END,
};

// clang-format off
PHP_CMPH_LOCAL
//#extern const zend_function_entry cmph_functions[];
const zend_function_entry cmph_functions[] = {
    PHP_FE_END
};
// clang-format on

zend_module_entry cmph_module_entry = {
    STANDARD_MODULE_HEADER_EX,
    NULL,
    cmph_deps,                /* Deps */
    PHP_CMPH_NAME,            /* Name */
    cmph_functions,           /* Functions */
    PHP_MINIT(cmph),          /* MINIT */
    PHP_MSHUTDOWN(cmph),      /* MSHUTDOWN */
    PHP_RINIT(cmph),          /* RINIT */
    PHP_RSHUTDOWN(cmph),      /* RSHUTDOWN */
    PHP_MINFO(cmph),          /* MINFO */
    PHP_CMPH_VERSION,         /* Version */
    PHP_MODULE_GLOBALS(cmph), /* Globals */
    PHP_GINIT(cmph),          /* GINIT */
    NULL,
    NULL,
    STANDARD_MODULE_PROPERTIES_EX,
};

#ifdef COMPILE_DL_CMPH
#if defined(ZTS)
ZEND_TSRMLS_CACHE_DEFINE()
#endif
ZEND_DLEXPORT zend_module_entry *get_module(void);
ZEND_GET_MODULE(cmph) // Common for all PHP extensions which are build as shared modules
#endif
