################################################################################
##
##  YOUR QUILL
##
################################################################################

macro(test name)
    add_executable(test_${name} ${name}.cpp)
    target_link_libraries(test_${name} PRIVATE yq_process BoostUT)
    add_test(NAME ${name} COMMAND test_${name} ${ARGN})
endmacro()

test(execute)
set_tests_properties(execute PROPERTIES TIMEOUT 10)
test(settings)
