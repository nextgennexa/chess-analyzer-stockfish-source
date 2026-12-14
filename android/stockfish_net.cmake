# Official Stockfish 19 network (package r4), shared by the in-process engine
# (android/CMakeLists.txt) and the standalone engine program
# (android-uci/CMakeLists.txt), so both embed the same weights.
#
# The release zip of this package already contains the network in
# android/net/. The git repository does not (98.5 MB): there it is downloaded
# once into android/net/ from tests.stockfishchess.org. Either way it is
# pinned by SHA-256, so every build embeds byte-identical weights.
#
# After include(): STOCKFISH_NET_NAME is set and the network sits in
# CMAKE_CURRENT_BINARY_DIR, where incbin (run from the build directory)
# finds it.
set(STOCKFISH_NET_NAME "nn-1a298aa575a0.nnue")
set(_net_sha256 "1a298aa575a085434d29027978dc36867fe9c5bcea9376654b7a8eba1e52dfc2")
set(_net_file "${CMAKE_CURRENT_LIST_DIR}/net/${STOCKFISH_NET_NAME}")
set(_net_sha "")
if(EXISTS "${_net_file}")
  file(SHA256 "${_net_file}" _net_sha)
endif()
if(NOT _net_sha STREQUAL _net_sha256)
  message(STATUS "Downloading Stockfish network ${STOCKFISH_NET_NAME}")
  file(DOWNLOAD "https://tests.stockfishchess.org/api/nn/${STOCKFISH_NET_NAME}"
    "${_net_file}.part"
    EXPECTED_HASH SHA256=${_net_sha256}
    TLS_VERIFY ON
    STATUS _net_status)
  list(GET _net_status 0 _net_code)
  if(NOT _net_code EQUAL 0)
    file(REMOVE "${_net_file}.part")
    message(FATAL_ERROR "Stockfish network download failed: ${_net_status}")
  endif()
  file(RENAME "${_net_file}.part" "${_net_file}")
  file(SHA256 "${_net_file}" _net_sha)
endif()
if(NOT _net_sha STREQUAL _net_sha256)
  message(FATAL_ERROR "Stockfish NNUE checksum mismatch")
endif()
configure_file("${_net_file}" "${CMAKE_CURRENT_BINARY_DIR}/${STOCKFISH_NET_NAME}" COPYONLY)
