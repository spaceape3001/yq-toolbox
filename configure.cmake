################################################################################
##
##  YOUR QUILL
##
################################################################################

if(NOT YOUR_QUILL_TOOLBOX)

    message("Configuring this project that's leveraging the Your Quill Toolbox")

    if( "${CMAKE_SOURCE_DIR}" STREQUAL "${CMAKE_BINARY_DIR}")
            # Mixing source and binary output is asking for trouble, best to avoid it
        message(SEND_ERROR "Building into the source directory is NOT recommended, choose another destination.")
    endif()

    if(${CMAKE_CXX_COMPILER_ID} STREQUAL "GNU")
        if(${CMAKE_CXX_COMPILER_VERSION} VERSION_LESS "16.0.0")
            message(FATAL_ERROR "GCC version is obsolete, upgrade.")
        endif()
        SET(GCC ON)
    else()
        SET(GCC OFF)
    endif()

    if(UNIX AND NOT APPLE)
        set(LINUX TRUE)
        set(CMAKE_GENERATOR "Unix Makefiles")
        get_filename_component(CMAKE_BUILD_TYPE ${CMAKE_BINARY_DIR} NAME)
    else()
        set(CMAKE_CONFIGURATION_TYPES Debug;Release)
    endif()

    message("Configuring for C++ compiiler ${CMAKE_CXX_COMPILER_ID}/${CMAKE_CXX_COMPILER_VERSION}")

    set(CMAKE_CXX_STANDARD 26)                  # C++26 is the standard (may be bumped in the future)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)

    set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY  ${CMAKE_BINARY_DIR}/bin)
    set(CMAKE_LIBRARY_OUTPUT_DIRECTORY  ${CMAKE_BINARY_DIR}/bin)
    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
    set(CMAKE_TEST_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
    set(CMAKE_DEBUG_POSTFIX D)


    set(CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/cmake ${CMAKE_MODULE_PATH})

    include(GroupFiles)
    include(LinkTest)

    #   Build Flags
    #   
    #   These are so users can customize how the toolbox/suite is built.
    #   At *this* point, options should have been already set, so default
    #   them to OFF if unspecified.
    #
    if(NOT DEFINED Build_ALL)
        set(Build_ALL           OFF)
    endif()
    
    if(NOT DEFINED Build_ASIO)
        set(Build_ASIO          ${Build_ALL})
    endif()
    if(NOT DEFINED Build_CURL)
        set(Build_CURL          ${Build_ALL})
    endif()
    if(NOT DEFINED Build_Doxygen)
        set(Build_Doxygen       ${Build_ALL})
    endif()
    if(NOT DEFINED Build_GLM)
        set(Build_GLM           ${Build_ALL})
    endif()
    if(NOT DEFINED Build_Qt6)
        set(Build_Qt6           ${Build_ALL})
    endif()
    if(NOT DEFINED Build_SDK)
        set(Build_SDK           ${Build_ALL})
    endif()
    if(NOT DEFINED Build_SQL)
        set(Build_SQL           ${Build_ALL})
    endif()
    if(NOT DEFINED Build_Timing)
        set(Build_Timing        ${Build_ALL})
    endif()
    if(NOT DEFINED Build_UnitTests)
        set(Build_UnitTests     ${Build_ALL})
    endif()
    if(NOT DEFINED Build_Vulkan)
        set(Build_Vulkan        ${Build_ALL})
    endif()
    

    #option(Feature_ApiDocumentation "Enable Doxygen API Generation?" ON)
    # option(Feature_PrecompiledHeaders "Enable Precompiled Headers" ON)
    # option(Developer_Build "Set for a development build" ON) # Disable for release-release

    message( "Build Type is " ${CMAKE_BUILD_TYPE})

    #   WARNING/OTHER DEFINITIONS
    add_definitions(
        -Wfatal-errors 
        -Wno-error=suggest-override
        -Wno-error=unused-function 
        -Wno-error=unused-variable 
        -Wno-free-nonheap-object
        -Wno-trigraphs                  # I mean... trigraphs were cool and all, now deprecated
        -Wall 
        -fno-strict-aliasing 
        -D_GNU_SOURCE 
        -fdiagnostics-color 
        -fdiagnostics-show-template-tree 
        -fno-elide-type 
        -fdiagnostics-path-format=inline-events 
        -fdiagnostics-generate-patch
        -freflection

        #   *WISH* I could use this... but gcc 14 is flagging default constructed std::variant
        #   AND I tried cmake release-only generator expressions only to get linker errors all over 
        #   the place.  So, it's being disabled.  (2025 Feb 8)
        
        -Wno-maybe-uninitialized 
    )

    if(${CMAKE_BUILD_TYPE} STREQUAL "Debug") # Why isn't this coming through normally???
        add_definitions(
            -D_DEBUG=1
        )
    elseif(${CMAKE_BUILD_TYPE} STREQUAL "Release")
        add_definitions(
            -DNDEBUG=1
        )
    endif()
    
    if(Build_ASIO)
        message("Configuring to use ASIO")
        add_definitions(-DASIO_STANDALONE -DYQ_USE_ASIO=1)
    endif()

    if(Build_CURL)
        message("Configuring to use CURL")
        add_definitions(-DYQ_USE_CURL=1)
        find_package(CURL REQUIRED)
    endif()

    if(Build_Doxygen)
        message("Configuring to use Doxygen")
        find_package(Doxygen REQUIRED)
    endif()

    if(Build_GLM)
        message("Configuring to use GLM")
        add_definitions(-DYQ_USE_GLM=1)
        find_package(glm 1.0.0 REQUIRED)
    endif()

    if(Build_Qt6)
        message("Configuring to use Qt6")
        add_definitions(-DYQ_USE_QT=1 -DYQ_USE_QT6=1)
    endif()

    if(Build_SQL)
        message("Configuring to use SQL")
        add_definitions(-DYQ_USE_SQL=1)
        find_package(SQLite3 REQUIRED)
    endif()

    if(Build_SDK)   
        message("Configuring to generate SDK")
    endif()

    if(Build_Timing)
        message("Configuring to log build timing")
        set_property(GLOBAL PROPERTY RULE_LAUNCH_COMPILE "${CMAKE_COMMAND} -E time")
    endif()

    if(Build_UnitTests)
        message("Configuring to generate unit tests")
        enable_testing()
    endif()
    
    if(Build_Vulkan)
        message("Configuring to use Vulkan")
        add_definitions(-DYQ_USE_VULKAN=1)
    endif()

    SET(YOUR_QUILL_TOOLBOX ${CMAKE_CURRENT_LIST_DIR})

    # Things we generally need....
    find_package(PkgConfig REQUIRED)

endif()


if(NOT COMMAND yq_vulkan)
    set(GLOBAL PROPERTY YQ_DATA)  
    set(GLOBAL PROPERTY YQ_QTLIB)  
    set(GLOBAL PROPERTY YQ_VKLIB)  
    
    set_property(GLOBAL PROPERTY YQ_TOOLBOX_ROOT ${CMAKE_CURRENT_LIST_DIR})
    
    #   Use to add a data directory
    macro(yq_data dir)
        file(REAL_PATH "${CMAKE_CURRENT_LIST_DIR}/${dir}" full)
        message("YQ data ${full}")
        get_property(tmp GLOBAL PROPERTY YQ_DATA)
        list(APPEND tmp ${full})
        set_property(GLOBAL PROPERTY YQ_DATA ${tmp})
    endmacro()

    #   Use this macro for non-gluon Qt libraries
    macro(yq_qtlib target)
        message("Qt library ${target}")
        get_property(tmp GLOBAL PROPERTY YQ_QTLIB)
        #get_target_property(tgt ${target} LIBRARY_OUTPUT_NAME)
        list(APPEND tmp ${target})
        set_property(GLOBAL PROPERTY YQ_QTLIB ${tmp})
    endmacro()

    #   Use this macro for non-tachyon vulkan libraries
    macro(yq_vklib target)
        message("Vulkan library ${target}")
        get_property(tmp GLOBAL PROPERTY YQ_VKLIB)
        #get_target_property(tgt ${target} LIBRARY_OUTPUT_NAME)
        list(APPEND tmp ${target})
        set_property(GLOBAL PROPERTY YQ_VKLIB ${tmp})
    endmacro()

    macro(yq_config)
        if(${CMAKE_SOURCE_DIR} STREQUAL ${CMAKE_CURRENT_LIST_DIR})
            get_property(YQUILL_DATA GLOBAL PROPERTY YQ_DATA)
            get_property(YQUILL_QTLIB GLOBAL PROPERTY YQ_QTLIB)
            get_property(YQUILL_VKLIB GLOBAL PROPERTY YQ_VKLIB)
            get_property(TOOLBOX_ROOT GLOBAL PROPERTY YQ_TOOLBOX_ROOT)
            message("toolbox root is ${TOOLBOX_ROOT}")
            configure_file(${TOOLBOX_ROOT}/yquill.cfg.in ${CMAKE_BINARY_DIR}/bin/yquill.cfg)
        endif()
    endmacro()
endif()





