////////////////////////////////////////////////////////////////////////////////
//
//  YOUR QUILL
//
////////////////////////////////////////////////////////////////////////////////

#include "Execute.hpp"
#include <yq/container/ByteArray.hpp>
#include <yq/core/Logging.hpp>

#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wdeprecated-enum-enum-conversion"
#include <pstream.h>
#pragma GCC diagnostic pop

namespace yq {
    ByteArray       ProcessDescriptor::execute(const ByteArray& stdInput, ByteArray* stdErrors, int *exit_code) const
    {
        ByteArray ret;
        if(!args.empty()){

            redi::pstreams::pmode   mode    = redi::pstreams::pstdout;
            if(!stdInput.empty())
                mode |= redi::pstreams::pstdin;
            if(stdErrors)
                mode |= redi::pstreams::pstderr;
            const std::string&  cmd = args[0];
            redi::pstream   proc(cmd, args, mode);
            auto p = proc.rdbuf();
            if(proc && !stdInput.empty()){
                proc.write(stdInput.data(), stdInput.size());
                p->peof();
            }

            // out() and err() select a pipe on the same stream. Remember EOF
            // per pipe and clear it before switching to the other one.
            auto read_available = [](std::istream& stream, ByteArray& data){
                char buf[1024];
                std::streamsize n = stream.readsome(buf, sizeof(buf));
                if(n > 0)
                    data.append(buf, n);
                if(!stream.eof())
                    return true;
                stream.clear();
                return false;
            };

            bool moreOut = true;
            bool moreErr = stdErrors != nullptr;
            while(proc && (moreOut || moreErr)){
                if(moreOut)
                    moreOut = read_available(proc.out(), ret);
                if(moreErr)
                    moreErr = read_available(proc.err(), *stdErrors);
            }

            p->close();
            if(exit_code)
                *exit_code   = p->status();
        }
        return ret;
    }
    
}
