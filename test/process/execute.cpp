////////////////////////////////////////////////////////////////////////////////
//
//  YOUR QUILL
//
////////////////////////////////////////////////////////////////////////////////

#include <boost/ut.hpp>
#include <yq/container/ByteArray.hpp>
#include <yq/process/Execute.hpp>

using namespace yq;
namespace ut = boost::ut;
using namespace ut;

int main()
{
    "separate stdout and stderr"_test = []{
        ProcessDescriptor pd{{"/bin/sh", "-c", "cat; printf warning >&2; printf tail"}};
        ByteArray errors;
        int status = -1;
        auto output = pd.execute(ByteArray("input", 5), &errors, &status);
        expect(output.as_view() == "inputtail");
        expect(errors.as_view() == "warning");
        expect(status == 0);
    };

    "keep reading after one pipe closes"_test = []{
        ProcessDescriptor pd{{"/bin/sh", "-c", "exec 2>&-; printf '%8192s' x"}};
        ByteArray errors;
        auto output = pd.execute({}, &errors);
        expect(output.size() == 8192u);
        expect(errors.empty());

        pd.args.back() = "exec 1>&-; printf '%8192s' y >&2";
        output = pd.execute({}, &errors);
        expect(output.empty());
        expect(errors.size() == 8192u);
    };

    "stdout without stderr capture"_test = []{
        ProcessDescriptor pd{{"/bin/sh", "-c", "printf result"}};
        expect(pd.execute({}).as_view() == "result");
    };

    return ut::cfg<>.run();
}
