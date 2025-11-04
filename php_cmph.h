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

#ifndef PHP_CMPH_H
#define PHP_CMPH_H

#include <sys/types.h>
#include "main/php.h"

#define PHP_CMPH_NAME "cmph"
#define PHP_CMPH_VERSION "0.1.0"
#define PHP_CMPH_RELEASE "2025-06-08"
#define PHP_CMPH_AUTHORS "John Boehr <jbboehr@gmail.com> (lead)"
#define PHP_CMPH_NAMESPACE "CMPH"
#define PHP_CMPH_MOTD "Think not that I am come to send peace on earth: I came not to send peace, but a sword. Matthew 10:34"

#if (__GNUC__ >= 4) || defined(__clang__) || defined(HAVE_FUNC_ATTRIBUTE_VISIBILITY)
#define PHP_CMPH_PUBLIC __attribute__((visibility("default")))
#define PHP_CMPH_LOCAL __attribute__((visibility("hidden")))
#elif defined(PHP_WIN32) && defined(PERF_EXPORTS)
#define PHP_CMPH_PUBLIC __declspec(dllexport)
#define PHP_CMPH_LOCAL
#else
#define PHP_CMPH_PUBLIC
#define PHP_CMPH_LOCAL
#endif

#if (__GNUC__ >= 3) || defined(__clang__)
#define PHP_CMPH_ATTR_NONNULL(...) __attribute__((nonnull(__VA_ARGS__)))
#define PHP_CMPH_ATTR_NONNULL_ALL __attribute__((nonnull))
#define PHP_CMPH_ATTR_WARN_UNUSED_RESULT __attribute__((warn_unused_result))
#define PHP_CMPH_ATTR_NORETURN __attribute__ ((noreturn))
#else
#define PHP_CMPH_ATTR_NONNULL(...)
#define PHP_CMPH_ATTR_NONNULL_ALL
#define PHP_CMPH_ATTR_WARN_UNUSED_RESULT
#define PHP_CMPH_ATTR_NORETURN
#endif

#if ((__GNUC__ >= 5) || ((__GNUC__ >= 4) && (__GNUC_MINOR__ >= 9))) || defined(__clang__)
#define PHP_CMPH_ATTR_RETURNS_NONNULL __attribute__((returns_nonnull))
#else
#define PHP_CMPH_ATTR_RETURNS_NONNULL
#endif

#ifndef ZEND_HOT
#if defined(__GNUC__) && ZEND_GCC_VERSION >= 4003
#define ZEND_HOT __attribute__((hot))
#else
#define ZEND_HOT
#endif
#endif

extern zend_module_entry cmph_module_entry;
#define phpext_cmph_ptr &cmph_module_entry

#if defined(ZTS) && ZTS
#include "TSRM.h"
#endif

#if defined(ZTS) && defined(COMPILE_DL_CMPH)
ZEND_TSRMLS_CACHE_EXTERN();
#endif

ZEND_BEGIN_MODULE_GLOBALS(cmph)
ZEND_END_MODULE_GLOBALS(cmph)

ZEND_EXTERN_MODULE_GLOBALS(cmph);

#define CMPH_G(v) ZEND_MODULE_GLOBALS_ACCESSOR(cmph, v)

#ifdef CMPH_DEBUG
#undef NDEBUG
#include <assert.h>
#endif

#endif /* PHP_CMPH_H */
