package d3

import "core:c"

foreign import ompi_lib "system:mpi"

// OpenMPI predefined handle structs (sizes match libmpi.so.40 ABI to avoid copy-relocation issues).
Ompi_Communicator :: struct {
	_: [64]u64, // 512 bytes
}

Ompi_Datatype :: struct {
	_: [64]u64, // 512 bytes
}

Ompi_Op :: struct {
	_: [256]u64, // 2048 bytes
}

MPI_Comm     :: ^Ompi_Communicator
MPI_Datatype :: ^Ompi_Datatype
MPI_Op       :: ^Ompi_Op

// Matches `struct ompi_status_public_t` in /usr/include/mpi.h (includes OpenMPI's 2 internal fields).
MPI_Status :: struct {
	MPI_SOURCE: c.int,
	MPI_TAG:    c.int,
	MPI_ERROR:  c.int,
	_cancelled: c.int,
	_ucount:    c.size_t,
}

MPI_SUCCESS       :: 0
MPI_ANY_SOURCE    :: -1
MPI_ANY_TAG       :: -1
MPI_STATUS_IGNORE :: (^MPI_Status)({})
MPI_IN_PLACE      :: rawptr(uintptr(1))

@(default_calling_convention = "c")
foreign ompi_lib {
	// Predefined communicators
	ompi_mpi_comm_world: Ompi_Communicator
	ompi_mpi_comm_self:  Ompi_Communicator
	ompi_mpi_comm_null:  Ompi_Communicator

	// Predefined datatypes
	ompi_mpi_byte:     Ompi_Datatype
	ompi_mpi_char:     Ompi_Datatype
	ompi_mpi_c_bool:   Ompi_Datatype
	ompi_mpi_int:      Ompi_Datatype
	ompi_mpi_int8_t:   Ompi_Datatype
	ompi_mpi_uint8_t:  Ompi_Datatype
	ompi_mpi_int16_t:  Ompi_Datatype
	ompi_mpi_uint16_t: Ompi_Datatype
	ompi_mpi_int32_t:  Ompi_Datatype
	ompi_mpi_uint32_t: Ompi_Datatype
	ompi_mpi_int64_t:  Ompi_Datatype
	ompi_mpi_uint64_t: Ompi_Datatype
	ompi_mpi_float:    Ompi_Datatype
	ompi_mpi_double:   Ompi_Datatype

	// Predefined reduction ops
	ompi_mpi_op_sum:  Ompi_Op
	ompi_mpi_op_prod: Ompi_Op
	ompi_mpi_op_min:  Ompi_Op
	ompi_mpi_op_max:  Ompi_Op
	ompi_mpi_op_band: Ompi_Op
	ompi_mpi_op_bor:  Ompi_Op
	ompi_mpi_op_bxor: Ompi_Op
	ompi_mpi_op_land: Ompi_Op
	ompi_mpi_op_lor:  Ompi_Op
	ompi_mpi_op_lxor: Ompi_Op

	// Lifecycle & communicator info
	MPI_Init        :: proc(argc: ^c.int, argv: ^[^]cstring) -> c.int ---
	MPI_Finalize    :: proc() -> c.int ---
	MPI_Initialized :: proc(flag: ^c.int) -> c.int ---
	MPI_Finalized   :: proc(flag: ^c.int) -> c.int ---
	MPI_Abort       :: proc(comm: MPI_Comm, errorcode: c.int) -> c.int ---
	MPI_Wtime       :: proc() -> c.double ---
	MPI_Comm_rank   :: proc(comm: MPI_Comm, rank: ^c.int) -> c.int ---
	MPI_Comm_size   :: proc(comm: MPI_Comm, size: ^c.int) -> c.int ---
	MPI_Barrier     :: proc(comm: MPI_Comm) -> c.int ---

	// Point-to-point
	MPI_Send      :: proc(buf: rawptr, count: c.int, datatype: MPI_Datatype, dest: c.int, tag: c.int, comm: MPI_Comm) -> c.int ---
	MPI_Recv      :: proc(buf: rawptr, count: c.int, datatype: MPI_Datatype, source: c.int, tag: c.int, comm: MPI_Comm, status: ^MPI_Status) -> c.int ---
	MPI_Get_count :: proc(status: ^MPI_Status, datatype: MPI_Datatype, count: ^c.int) -> c.int ---

	// Collectives
	MPI_Bcast     :: proc(buffer: rawptr, count: c.int, datatype: MPI_Datatype, root: c.int, comm: MPI_Comm) -> c.int ---
	MPI_Scatter   :: proc(sendbuf: rawptr, sendcount: c.int, sendtype: MPI_Datatype, recvbuf: rawptr, recvcount: c.int, recvtype: MPI_Datatype, root: c.int, comm: MPI_Comm) -> c.int ---
	MPI_Scatterv  :: proc(sendbuf: rawptr, sendcounts: [^]c.int, displs: [^]c.int, sendtype: MPI_Datatype, recvbuf: rawptr, recvcount: c.int, recvtype: MPI_Datatype, root: c.int, comm: MPI_Comm) -> c.int ---
	MPI_Gather    :: proc(sendbuf: rawptr, sendcount: c.int, sendtype: MPI_Datatype, recvbuf: rawptr, recvcount: c.int, recvtype: MPI_Datatype, root: c.int, comm: MPI_Comm) -> c.int ---
	MPI_Gatherv   :: proc(sendbuf: rawptr, sendcount: c.int, sendtype: MPI_Datatype, recvbuf: rawptr, recvcounts: [^]c.int, displs: [^]c.int, recvtype: MPI_Datatype, root: c.int, comm: MPI_Comm) -> c.int ---
	MPI_Reduce    :: proc(sendbuf: rawptr, recvbuf: rawptr, count: c.int, datatype: MPI_Datatype, op: MPI_Op, root: c.int, comm: MPI_Comm) -> c.int ---
	MPI_Allreduce :: proc(sendbuf: rawptr, recvbuf: rawptr, count: c.int, datatype: MPI_Datatype, op: MPI_Op, comm: MPI_Comm) -> c.int ---
}

// Convenience handle aliases matching C MPI macros
MPI_COMM_WORLD: MPI_Comm = &ompi_mpi_comm_world
MPI_COMM_SELF:  MPI_Comm = &ompi_mpi_comm_self
MPI_COMM_NULL:  MPI_Comm = &ompi_mpi_comm_null

MPI_BYTE:     MPI_Datatype = &ompi_mpi_byte
MPI_CHAR:     MPI_Datatype = &ompi_mpi_char
MPI_C_BOOL:   MPI_Datatype = &ompi_mpi_c_bool
MPI_INT:      MPI_Datatype = &ompi_mpi_int
MPI_INT8_T:   MPI_Datatype = &ompi_mpi_int8_t
MPI_UINT8_T:  MPI_Datatype = &ompi_mpi_uint8_t
MPI_INT16_T:  MPI_Datatype = &ompi_mpi_int16_t
MPI_UINT16_T: MPI_Datatype = &ompi_mpi_uint16_t
MPI_INT32_T:  MPI_Datatype = &ompi_mpi_int32_t
MPI_UINT32_T: MPI_Datatype = &ompi_mpi_uint32_t
MPI_INT64_T:  MPI_Datatype = &ompi_mpi_int64_t
MPI_UINT64_T: MPI_Datatype = &ompi_mpi_uint64_t
MPI_FLOAT:    MPI_Datatype = &ompi_mpi_float
MPI_DOUBLE:   MPI_Datatype = &ompi_mpi_double

MPI_SUM:  MPI_Op = &ompi_mpi_op_sum
MPI_PROD: MPI_Op = &ompi_mpi_op_prod
MPI_MIN:  MPI_Op = &ompi_mpi_op_min
MPI_MAX:  MPI_Op = &ompi_mpi_op_max
MPI_BAND: MPI_Op = &ompi_mpi_op_band
MPI_BOR:  MPI_Op = &ompi_mpi_op_bor
MPI_BXOR: MPI_Op = &ompi_mpi_op_bxor
MPI_LAND: MPI_Op = &ompi_mpi_op_land
MPI_LOR:  MPI_Op = &ompi_mpi_op_lor
MPI_LXOR: MPI_Op = &ompi_mpi_op_lxor
