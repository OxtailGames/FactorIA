// .usdc files written by another program's writer, from the text fixtures beside them (`usdcat <name>.usda --out
// <name>.usdc`): the two readers have to make the same model of each pair. The reader's other tests build their
// binary files themselves; nothing here needs that program.
#include <doctest.h>

#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/strings.h"

using fa::assets_detail::import_usd_bytes;
using fa::assets_detail::ImportRequest;

namespace {

const char* kArcsText = R"usd(#usda 1.0
(
    defaultPrim = "World"
    metersPerUnit = 1
    upAxis = "Y"
    endTimeCode = 24
    timeCodesPerSecond = 24
)

class Xform "_Base"
{
    double3 xformOp:translate = (0, 0, 2)
    uniform token[] xformOpOrder = ["xformOp:translate"]

    def Mesh "Inherited"
    {
        int[] faceVertexCounts = [4]
        int[] faceVertexIndices = [0, 1, 2, 3]
        point3f[] points = [(0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0)]
    }
}

def Xform "World"
{
    def "Inh" (
        prepend inherits = </_Base>
    )
    {
    }

    def "Ref" (
        prepend references = </_Base> (offset = 2; scale = 1)
        displayName = "A referenced piece"
    )
    {
        double3 xformOp:translate = (3, 0, 0)
    }

    def Xform "Var" (
        variants = {
            string shape = "tall"
        }
        prepend variantSets = "shape"
    )
    {
        variantSet "shape" = {
            "flat" {
                def Xform "Flat"
                {
                }
            }
            "tall" {
                double3 xformOp:scale = (1, 3, 1)
                uniform token[] xformOpOrder = ["xformOp:scale"]

                def Mesh "Tall"
                {
                    int[] faceVertexCounts = [3]
                    int[] faceVertexIndices = [0, 1, 2]
                    point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]
                    color3f[] primvars:displayColor = [(1, 0.5, 0)]
                    texCoord2f[] primvars:st = [(0, 0), (1, 0), (0, 1)] (
                        interpolation = "faceVarying"
                    )
                    int[] primvars:st:indices = [2, 1, 0]
                }
            }
        }
    }

    def Xform "Spin"
    {
        float xformOp:rotateZ.timeSamples = {
            0: 0,
            24: 90,
        }
        quatf xformOp:orient = (1, 0, 0, 0)
        uniform token[] xformOpOrder = ["xformOp:orient", "xformOp:rotateZ"]
    }
}
)usd";

const char* kArcsCrate =
    "UFhSLVVTREMACAAAAAAAAGYIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    "AAAAAAAAAAIAAAAAAAAACQAAAAIAAAAEAAAAAAAAAA4AAAAPAAAAEAAAABEAAAAgAQAAAAAAAAACAAAAIAEAAAAAAAAAAAAAAAIAAAAAAAAA"
    "AAAAQAAAAAAAAPA/AAAAAAAAAAABAAAAAAAAABcAAAADAAAAAAAAABgAAAAZAAAAGgAAAAEAAAAAAAAAAgAAAAMAAAAgAQAAAAAAAAACAAAA"
    "AQAAAAAAAAAcAAAAAgAAAAAAAAAhAAAAHQAAAAEAAAAAAAAAIwAAAAEAAAAAAAAAJQAAAAIAAAAAAAAAJgAAABoAAAAGAAAAAAAAACkAAAAq"
    "AAAAKwAAACwAAAAtAAAALgAAAAEAAAAAAAAALwAAAAIAAAAAAAAAFwAAABoAAAADAAAAAAAAACkAAAAqAAAAKwAAAAEAAAAAAAAAAwAAAAEA"
    "AAAAAAAABAAAAAMAAAAAAAAAAAAAAAEAAAACAAAABAAAAAAAAAAAAAAAAQAAAAIAAAADAAAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    "gD8AAAAAAAAAAAAAAAAAAIA/AAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAIA/AAAAAAAAAAAAAIA/AAAA"
    "AAEAAAAAAAAAAACAPwAAAD8AAAAAAAAAAAMAAAAAAAAAAAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AwAAAAAAAAACAAAAAQAAAAAAAAAAAAAA"
    "AAAAAAAAAAAAAIA/AAAAAAIAAAAAAAAAGQAAABgAAAABAAAAAAAAACYAAAAAAAAAAQAAAAAAAAAXAAAAIAAAAAAAAAACAAAAAAAAAAAAAAAA"
    "AAAAAAAAAAAAOEDMAgAAAAAwAAgAAAAAAAAAAgAAAAAAAAAAAAAAAAAIQAAAtEIAAAhAPgAAAAAAAACMAgAAAAAAAAYCAAAAAAAAAPMrOy0p"
    "AGRlZmF1bHRQcmltAFdvcmxkAG1ldGVyc1BlclVuaXQAdXBBeGlzAFkAZW5kVGltZUNvZGUAdAkAACYA8VVTZWNvbmQAcHJpbUNoaWxkcmVu"
    "AF9CYXNlAABzcGVjaWZpZXIAdHlwZU5hbWUAWGZvcm0ASW5oAFJlZgBWYXIAU3BpbgBpbmhlcml0UGF0aHMAcmVmZXJlbmNlcwBkaXNwbGF5"
    "OwAlQSAZAPAFZCBwaWVjZQBwcm9wZXJ0aWVzAHhZAMVPcDp0cmFuc2xhdGUSAHVyb3RhdGVaEABkb3JpZW50DwD2Ek9yZGVyAHZhcmlhbnRT"
    "ZWxlY3Rpb24Ac2hhcGUAdGFsbBwAEHSHABdzEAAF8AADPwAFEABhZmxhdAB7RABHPX0ARg4AABoAMH0AVFgABLIAVHNjYWxlLgAAcgD3CH0A"
    "TWVzaABmYWNlVmVydGV4Q291bnRzEQCwSW5kaWNlcwBwb2kZAAB8AVN2YXJzOi8BUUNvbG9ykgEBFgAoc3QMACM6aT0AEkl0AfIAZWQAY3Vz"
    "dG9tAGludFtd3wBkYmlsaXR5HQICaABgM2ZbXQBjWwABCgABmABAb3JkMhcAkWludGVycG9sYT0BAboA8RNhcnlpbmcAcXVhdGYAZmxvYXQA"
    "ZG91YmxlMwB0b2tlbltdRwKAU2FtcGxlcwAEAAAAAAAAAAoAAAAVAAAAHAAAAB0AAAA4AAAAAAAAAEAAAAAAAAAAAPAhAAAAAFVVVVEVVUUV"
    "UFRVRVBBAQIBAgEBAwH8CgEBAgUDAQHoDvYK9f0OGtwmAdknAgCgBPzZJ9kn2SYBCi0BAAAAAAAAACACAAEAsAtAAACAPwAACUAFDwABEAAg"
    "wEEQAAQIABFYGAARKQYAUAAAKkANBwBBAAtAaAgAMSkAgAgAMSIAjQgAMSMAAQgAMQpAtggAMykAwggAEdYIADEtAOYIADEhAPMIADMpAP8I"
    "ABEPOQAzKQAbCAATJwgAESggADMLQDcQAAK4ADMqQFcQABNjCAATcwgAAS8AQQABQDEJAADQAAACADEsQIcgADMDgJMIABOfCAATswgAEDQn"
    "AEEAC0DQEAAiGIBpADMYgDUYABM4EAATNhAAEVAQADMUgDgQABFwEAAzA4A5EAARhBAAMxEAOhAAEzsIACABA2EAMRdAAxAAMRdAAGkAMRdA"
    "PBAAIAtAHgAAsAARmEAAMwuAqAgAE7gIAIDEAgAAAAAuAIoAAAAAAAAAkwAAAAAAAAAA8A0BAAAAAVBQVVBUBFVFUVFFVQEFFVRQVVVVVRUF"
    "BgDwYVVVUFFFVQUA+gf3BwP2BwTzBwbyBwfvEu4T7Qf4FOsHD+kY8BHmBw8F5RzhHALgHAPfHATeHAf7BtwcB/sH2xwK+AnZHAz2C9YcDdUc"
    "EPIP0xwT7xLQHBPvE88cE+8UzhwXyxwXAsocFwPJHBLwGsgeAAAAAAAAAB4AAAAAAAAAJAAAAAAAAAAA8BIBAAAAERUFUFVBVQUAAhXsEQTr"
    "DgTvAgICAu0YA+8CAgIlAAAAAAAAAADwE/////9VVVVUBUBVAAr4DAHaKNYB/ioSAgSzDD+yN+D9SaglAAAAAAAAAADwEwEAAABVVUFBURUU"
    "Bf8X6gL8BvwA/gL8AP8AAAAA/gD/AP4eAAAAAAAAABUAAAAAAAAAAPADAQAAABEAQAEAQAAEAAL3CgL6HAAAAAAAAAAA8AoFAAAAVVRVBAAE"
    "AAAABwQDBAYCAgMDBAQGFQAAAAAAAAAAgAAAAAAFUBUECACAB/8F//wE/PsGAAAAAAAAAFRPS0VOUwAAAAAAAAAAAAAMAwAAAAAAAB4CAAAA"
    "AAAAU1RSSU5HUwAAAAAAAAAAACoFAAAAAAAAGAAAAAAAAABGSUVMRFMAAAAAAAAAAAAAQgUAAAAAAACFAQAAAAAAAEZJRUxEU0VUUwAAAAAA"
    "AADHBgAAAAAAAKMAAAAAAAAAUEFUSFMAAAAAAAAAAAAAAGoHAAAAAAAAlgAAAAAAAABTUEVDUwAAAAAAAAAAAAAAAAgAAAAAAABmAAAAAAAA"
    "AA==";

const char* kSkinText = R"usd(#usda 1.0
(
    defaultPrim = "Char"
    metersPerUnit = 1
    upAxis = "Y"
    endTimeCode = 24
    timeCodesPerSecond = 24
)

def SkelRoot "Char" (
    prepend apiSchemas = ["SkelBindingAPI"]
)
{
    rel skel:skeleton = </Char/Skel>
    rel skel:animationSource = </Char/Anim>

    def Mesh "Body" (
        prepend apiSchemas = ["SkelBindingAPI"]
    )
    {
        int[] faceVertexCounts = [3]
        int[] faceVertexIndices = [0, 1, 2]
        point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 2, 0)]
        int[] primvars:skel:jointIndices = [0, 0, 1] (
            elementSize = 1
            interpolation = "vertex"
        )
        float[] primvars:skel:jointWeights = [1, 1, 1] (
            elementSize = 1
            interpolation = "vertex"
        )
        matrix4d primvars:skel:geomBindTransform = ( (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1) )
        uniform token[] skel:blendShapes = ["bulge"]
        rel skel:blendShapeTargets = </Char/Body/bulge>

        def BlendShape "bulge"
        {
            uniform vector3f[] offsets = [(0.5, 0, 0)]
            uniform int[] pointIndices = [1]
            uniform vector3f[] inbetweens:half:offsets = [(0.4, 0, 0)] (
                weight = 0.5
            )
        }
    }

    def Skeleton "Skel"
    {
        uniform token[] joints = ["hip", "hip/knee"]
        uniform matrix4d[] bindTransforms = [( (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1) ), ( (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 1, 0, 1) )]
        uniform matrix4d[] restTransforms = [( (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1) ), ( (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 1, 0, 1) )]
    }

    def SkelAnimation "Anim"
    {
        uniform token[] joints = ["hip/knee"]
        float3[] translations = [(0, 1, 0)]
        quatf[] rotations.timeSamples = {
            0: [(1, 0, 0, 0)],
            24: [(0.7071068, 0, 0, 0.7071068)],
        }
        half3[] scales = [(1, 1, 1)]
        uniform token[] blendShapes = ["bulge"]
        float[] blendShapeWeights.timeSamples = {
            0: [0],
            24: [1],
        }
    }
}
)usd";

const char* kSkinCrate =
    "UFhSLVVTREMACAAAAAAAAJ8JAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    "AAAAAAAAAAEAAAAAAAAAAgAAACABAAAAAAAAAA4AAAADAAAAAAAAAA8AAAAQAAAAEQAAAAIAAAAAAAAAEwAAABQAAAAGAAAAAAAAABYAAAAX"
    "AAAAGAAAABkAAAAaAAAAGwAAAAEAAAAAAAAAHQAAAAgAAAAAAAAAHgAAAB8AAAAgAAAAIQAAACIAAAAjAAAAJAAAACUAAAADAAAAAAAAACcA"
    "AAAoAAAAKQAAAAMAAAAAAAAAFgAAACsAAAAsAAAAAAAAAAAAAAIAAAAAAAAAAAAAAAAA8D8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    "AAAAAAAAAAAAAPA/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADwPwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    "AAAAAAAAAAAA8D8AAAAAAADwPwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8D8AAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    "AAAAAAAAAAAAAAAAAAAAAPA/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAPA/AAAAAAAAAAAAAAAAAADwPwEAAAAAAAAAHQAAAAEAAAAAAAAAAwAA"
    "AAMAAAAAAAAAAAAAAAEAAAACAAAAAAAAAAEAAAAAAAAAzczMPgAAAAAAAAAAAAAAAAEAAAAAAAAANgAAAAAAAAACAAAAAAAAADcAAAA2AAAA"
    "AQAAAAAAAAAAAAA/AAAAAAAAAAABAAAAAAAAAAEAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAAAAAAAAAABAAAAAAAMAAAAA"
    "AAAAAAAAAAAAAAABAAAAAwAAAAAAAAAAAIA/AACAPwAAgD8AAAAAAQAAAAAAAAAAPAA8ADwDAQAAAAAAAAACAAAAAwEAAAAAAAAABAAAAAMB"
    "AAAAAAAAAAUAAAAAAAABAAAAAAAAAAAAAAAAAIA/AAAAAAAAAAABAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAIA/AQAA"
    "AAAAAAAAAIA/AAAAAAEAAAAAAAAAAAAAAAAAAAD0BDU/9AQ1PyAAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAADhAqAMAAAAAMAAIAAAA"
    "AAAAAAIAAAAAAAAAUAMAAAAACIB4AwAAAAAIgAgAAAAAAAAAqAMAAAAAMAAIAAAAAAAAAAIAAAAAAAAAYAMAAAAAEYCIAwAAAAARgEIAAAAA"
    "AAAA7wIAAAAAAABDAgAAAAAAAADzKjstKQBkZWZhdWx0UHJpbQBDaGFyAG1ldGVyc1BlclVuaXQAdXBBeGlzAFkAZW5kVGltZUNvZGUAdAkA"
    "ACYA8SxTZWNvbmQAcHJpbUNoaWxkcmVuAABzcGVjaWZpZXIAdHlwZU5hbWUAU2tlbFJvb3QAYXBpU2NoZW1hcxQA8QBCaW5kaW5nQVBJAEJv"
    "ZHkUAPAHAEFuaW0AcHJvcGVydGllcwBza2VsOgUAQmV0b24OAOJhbmltYXRpb25Tb3VyY2AAADcAARQA4QBqb2ludHMAdHJhbnNsEwBTcwBy"
    "b3QKAPkBc2NhbGVzAGJsZW5kU2hhcAwA8BFXZWlnaHRzAE1lc2gAYnVsZ2UAZmFjZVZlcnRleENvdVgABhEAkkluZGljZXMAcHEAAAcBQXZh"
    "cnOtABE6hgAFIgAOGwAEawAKNgBAZ2VvbRYBEFS9AEJmb3Jt8QAIrgAACwEHEQCVVGFyZ2V0cwBC0QBQAG9mZnMTAAGYAASDAPQBaW5iZXR3"
    "ZWVuczpoYWxmOiUAAJwBAVoBGGJ3AGVzAHJlc3SGAPQQcwBjdXN0b20AbWF0cml4NGRbXQB2YXJpYWJpbGl0eUkC8AQAZmxvYXRbXQB0b2tl"
    "bltdAGluDgDBdmVjdG9yM2ZbXQB3YQGQAGhpcC9rbmVlCQACPwEBHgAEXgDAAGVsZW1lbnRTaXplRABCZXJwb8oBIQB2iwFQAHF1YXRQAADL"
    "ABAzcQABBgFSUGF0aHOFAAEVALBpbWVTYW1wbGVzAAAAAAAAAAAAOAAAAAAAAAA+AAAAAAAAAABSAAAAAFUBAMBFFVBFFQUVAQIBAgEFAGD7"
    "CvkH+f0FAPAABxveJAHbJNwl2yXbJQX7BgCQCgH12yUPzCURPwEAAAAAAAAAIAIAAQCwC0AAAIA/AAAJQAUPAAEQACDAQRAABAgAEVgYABEp"
    "BgBQAAAqQAwHAEEAC0BkCAAxIABxCAAzKQCFCAARFQgAMQtAlQgAMSkAHAgAMQtAtQgAMykAwQgAESYIADELQOkIADEpACoIADELQP0IAARw"
    "ADEBQC4QADELQAEIADEsQBgJADEPgDEQAACwAAACADAsQDIHAEEAC0Ag2QAzC4AzEAARLBAAMwOAOAgAEzQYABFQEACxGIAAAAA/AAAIQGgQ"
    "ADMLgHgIABGICAAxGICcCAAzA4A4OAARqBAAMxiAORAAkQEBAQEAAA9A1BgAIQOAnwBDAANAPCAAEegYADMIgD0QABM+CAAgAAMJADEZgA4I"
    "ADMiABsIABMoCAAQQB8AQQALQDgQADEYgKAIAKAuAOgDAAAAAC4AggAAAAAAAACSAAAAAAAAAADwAwEAAAABUAAVVVFRUUBVVVVVFQUAAAIA"
    "MBVUFAcA8GFVRVUFAPoH9QcF8wcH+wbwBwruBwzsFegVBvwF5BUI/QTiFQj9BeEVC/cK3hUG/AzdFQb8DdwVC/cO2xUI+g/aFRLzDtgVFPEQ"
    "1hUI/RHTFQQU/tMVG+oXzxcbzhcczRcdzBUg5RzKFQQdyRUa6x7IHAAAAAAAAAAcAAAAAAAAACAAAAAAAAAAAPAOAQAAAFFFUREQFVEAFgPo"
    "BQQJBegGBgXrBwP2BwclAAAAAAAAAADwE/////9VVVFBURVVCfnqASTUAQT+AibT/QL9AUG6AjjFFeobAAAAAAAAAADwCQAAAAARBVABAEVF"
    "/wEH+f4P8/8B/gEB/hwAAAAAAAAAEwAAAAAAAAAA8AEBAAAAAUAAAAABUAACAuwOHQAAAAAAAAAA8AsFAAAAVRVAAFBRBQAHBgQGBAQGB8FG"
    "A7dMAxUAAAAAAAAAAPADAAAAAAUQAAAARAUH//sH+Qf5BgAAAAAAAABUT0tFTlMAAAAAAAAAAAAAGAQAAAAAAABbAgAAAAAAAFNUUklOR1MA"
    "AAAAAAAAAABzBgAAAAAAAAgAAAAAAAAARklFTERTAAAAAAAAAAAAAHsGAAAAAAAAlQEAAAAAAABGSUVMRFNFVFMAAAAAAAAAEAgAAAAAAACi"
    "AAAAAAAAAFBBVEhTAAAAAAAAAAAAAACyCAAAAAAAAIgAAAAAAAAAU1BFQ1MAAAAAAAAAAAAAADoJAAAAAAAAZQAAAAAAAAA=";

}  // namespace

TEST_CASE("usd: a .usdc from another writer gives the same model as the text it was made from") {
    ImportRequest request;
    request.source = "model.usd";
    request.dest = "assets/models/model.glb";
    for (const auto& [text, crate] : {std::pair{kArcsText, kArcsCrate}, std::pair{kSkinText, kSkinCrate}}) {
        const std::string source = text;
        const auto fromText = import_usd_bytes({source.begin(), source.end()}, request);
        const auto fromCrate = import_usd_bytes(fa::base64_decode(crate), request);
        REQUIRE_MESSAGE(fromText.ok(), (fromText.ok() ? std::string() : fromText.error().message));
        REQUIRE_MESSAGE(fromCrate.ok(), (fromCrate.ok() ? std::string() : fromCrate.error().message));
        CHECK(fromText->details["encoding"] == "usda");
        CHECK(fromCrate->details["encoding"] == "usdc");
        REQUIRE_FALSE(fromText->files.empty());
        REQUIRE(fromCrate->files.size() == fromText->files.size());
        CHECK(fromCrate->files[0].bytes == fromText->files[0].bytes);
        CHECK(fromCrate->warnings == fromText->warnings);
    }
}
