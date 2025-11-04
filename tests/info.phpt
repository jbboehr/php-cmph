--TEST--
phpinfo
--EXTENSIONS--
cmph
--FILE--
<?php
phpinfo(INFO_MODULES);
--EXPECTF--
%A
cmph
%A
Version => %A
Released => %A
Authors => %A
%A
