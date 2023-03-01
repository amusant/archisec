scriptdir="$( dirname -- $( realpath "$0"; );)";
echo $0
local=$scriptdir/deps/local
echo hostroot=$local
export PATH=$local/bin:$PATH
export LD_LIBRARY_PATH=$local/lib:$local/lib32/:$local/lib64
