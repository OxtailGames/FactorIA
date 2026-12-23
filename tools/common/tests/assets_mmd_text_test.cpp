// The text of MMD files: code page 932, UTF-16LE and UTF-8 become UTF-8, and what is not text is replaced and counted.
#include <doctest.h>

#include <string>

#include "sjis.h"

using namespace fa::mmd;

TEST_CASE("mmd text: code page 932 names") {
    std::size_t replaced = 0;
    // 左足ＩＫ, 全ての親, half width katakana, ASCII and the user-defined area.
    CHECK(decode_cp932("\x8d\xb6\x91\xab\x82\x68\x82\x6a", replaced) == "左足ＩＫ");
    CHECK(decode_cp932("\x91\x53\x82\xc4\x82\xcc\x90\x65", replaced) == "全ての親");
    CHECK(decode_cp932("\xb3\xa8\xdd\xb8", replaced) == "ｳｨﾝｸ");
    CHECK(decode_cp932("Bone_01", replaced) == "Bone_01");
    CHECK(decode_cp932("\x83\x5a\x83\x93\x83\x5e\x81\x5b", replaced) == "センター");
    CHECK(decode_cp932("\xf0\x40", replaced) == "\xee\x80\x80");  // U+E000
    CHECK(replaced == 0);
}

TEST_CASE("mmd text: a fixed field ends at its NUL and bad bytes are replaced") {
    std::size_t replaced = 0;
    CHECK(decode_cp932(std::string("\x8e\xf1\0\xfd\xfd", 5), replaced) == "首");
    CHECK(replaced == 0);
    // A lead byte cut off at the end of a fixed field, a byte that is never used and a lead with no such trail.
    CHECK(decode_cp932("\x8e\xf1\x8e", replaced) == "首\xef\xbf\xbd");
    CHECK(replaced == 1);
    replaced = 0;
    CHECK(decode_cp932("a\xfe\x62", replaced) == "a\xef\xbf\xbd"
                                                 "b");
    CHECK(replaced == 1);
    replaced = 0;
    // 0x81 0x30 is no character: the lead goes, the digit stays.
    CHECK(decode_cp932("\x81\x30", replaced) == "\xef\xbf\xbd"
                                                "0");
    CHECK(replaced == 1);
}

TEST_CASE("mmd text: UTF-16LE and UTF-8") {
    std::size_t replaced = 0;
    CHECK(decode_utf16le(std::string("\x96\x99\x66\x30\x00\x4e", 6), replaced) == "首て一");
    CHECK(decode_utf16le(std::string("\x3d\xd8\x00\xde", 4), replaced) == "\xf0\x9f\x98\x80");  // a pair
    CHECK(replaced == 0);
    CHECK(decode_utf16le(std::string("\x3d\xd8\x41\x00\x41", 5), replaced) == "\xef\xbf\xbd"
                                                                              "A\xef\xbf\xbd");
    CHECK(replaced == 2);
    replaced = 0;
    CHECK(clean_utf8("首 ok", replaced) == "首 ok");
    CHECK(replaced == 0);
    CHECK(clean_utf8("\xc0\xaf\xed\xa0\x80", replaced).size() == 15);  // overlong and a surrogate: five replacements
    CHECK(replaced == 5);
}

TEST_CASE("mmd text: the length a name takes in code page 932") {
    CHECK(cp932_length("Bone") == 4);
    CHECK(cp932_length("左足ＩＫ") == 8);
    CHECK(cp932_length("ｳｨﾝｸ2") == 5);
}
