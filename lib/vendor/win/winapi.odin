package windows
import "../c"

// common
SHORT :: c.short
USHORT :: c.ushort
INT :: c.int
UINT :: c.uint
LONG :: c.long
ULONG :: c.ulong
LONGLONG :: c.longlong
ULONGLONG :: c.ulonglong
GROUP :: UINT

BYTE :: byte
WORD :: u16
DWORD :: u32
ULONG_PTR :: uintptr
VOID :: rawptr
PVOID :: rawptr
LPVOID :: rawptr

BOOL :: b32
LPWSTR :: [^]u16
LPCWSTR :: cstring16
HANDLE :: distinct uintptr
HMODULE :: distinct HANDLE
HINSTANCE :: distinct HANDLE
HWND :: distinct HANDLE
HMONITOR :: distinct HANDLE
HICON :: distinct HANDLE
HCURSOR :: distinct HANDLE
HBRUSH :: distinct HANDLE
HDC :: distinct HANDLE
HGLRC :: distinct HANDLE

MonitorInfoFlags :: bit_set[enum {
  MONITORINFOF_PRIMARY,
};u32]
MONITORINFO :: struct {
  cbSize:        DWORD,
  monitor, work: RECT,
  flags:         MonitorInfoFlags,
}

SECURITY_ATTRIBUTES :: struct {
  nLength:              DWORD,
  lpSecurityDescriptor: LPVOID,
  bInheritHandle:       BOOL,
}
GUID :: struct {
  Data1: DWORD,
  Data2: WORD,
  Data3: WORD,
  Data4: [8]BYTE,
}
LUID :: struct {
  LowPart:  DWORD,
  HighPart: LONG,
}

PLUID :: ^LUID
PGUID :: ^GUID
PCGUID :: ^GUID
LPGUID :: ^GUID
LPCGUID :: ^GUID
REFIID :: ^GUID
REFGUID :: GUID
IID :: GUID
LPIID :: ^IID
CLSID :: GUID
REFCLSID :: ^CLSID
LPCLSID :: ^CLSID

INFINITE :: max(DWORD)
POINT :: struct {
  x, y: LONG,
}
RECT :: struct {
  left, top:     LONG,
  right, bottom: LONG,
}

foreign import kernel32 "system:Kernel32.lib"
@(default_calling_convention = "system")
foreign kernel32 {
  CreateEventW :: proc(lpEventAttributes: ^SECURITY_ATTRIBUTES, bManualReset: BOOL, bInitialState: BOOL, lpName: LPCWSTR) -> HANDLE ---
  WaitForSingleObject :: proc(hHandle: HANDLE, dwMilliseconds: DWORD) -> DWORD ---
}

// hresult
HRESULT :: distinct i32
S_OK :: HRESULT(0)
E_NOINTERFACE :: transmute(HRESULT)(u32(0x80004002))
E_POINTER :: transmute(HRESULT)(u32(0x80004003))
E_OUTOFMEMORY :: transmute(HRESULT)(u32(0x8007000e))
E_INVALIDARG :: transmute(HRESULT)(u32(0x80070057))
E_NOTFOUND :: transmute(HRESULT)(u32(0x80070490))

// overlapped
OVERLAPPED :: struct {
  Internal:     ^ULONG,
  InternalHigh: ^ULONG,
  using _:      struct #raw_union {
    using _: struct {
      Offset:     DWORD,
      OffsetHigh: DWORD,
    },
    Pointer: rawptr,
  },
  hEvent:       HANDLE,
}
WSAOVERLAPPED :: ^OVERLAPPED
WSAOVERLAPPED_COMPLETION_ROUTINE :: #type proc "system" (dwError: DWORD, cbTransferred: DWORD, lpOverlapped: ^WSAOVERLAPPED, dwFlags: DWORD)

// WSAData
WSADESCRIPTION_LEN :: 256
WSASYS_STATUS_LEN :: 128
WSADATA :: struct {
  wVersion:       u16,
  wHighVersion:   u16,
  iMaxSockets:    u16,
  iMaxUdpDg:      u16,
  lpVendorInfo:   [^]u8,
  szDescription:  [WSADESCRIPTION_LEN + 1]byte,
  szSystemStatus: [WSASYS_STATUS_LEN + 1]byte,
}
#assert(size_of(WSADATA) == 408)
WSABUF :: struct {
  buf_len: ULONG,
  buf:     [^]byte,
}
QOS :: struct {
  SendingFlowspec:   FLOWSPEC,
  ReceivingFlowspec: FLOWSPEC,
  ProviderSpecific:  WSABUF,
}
FLOWSPEC :: struct {
  TokenRate:          ULONG, /* In Bytes/sec */
  TokenBucketSize:    ULONG, /* In Bytes */
  PeakBandwidth:      ULONG, /* In Bytes/sec */
  Latency:            ULONG, /* In microseconds */
  DelayVariation:     ULONG, /* In microseconds */
  ServiceType:        ULONG,
  MaxSduSize:         ULONG, /* In Bytes */
  MinimumPolicedSize: ULONG, /* In Bytes */
}
WSAPROTOCOL_INFOW :: struct {
  dwServiceFlags1:    DWORD,
  dwServiceFlags2:    DWORD,
  dwServiceFlags3:    DWORD,
  dwServiceFlags4:    DWORD,
  dwProviderFlags:    DWORD,
  ProviderId:         GUID,
  dwCatalogEntryId:   DWORD,
  ProtocolChain:      WSAPROTOCOLCHAIN,
  iVersion:           INT,
  iAddressFamily:     INT,
  iMaxSockAddr:       INT,
  iMinSockAddr:       INT,
  iSocketType:        INT,
  iProtocol:          INT,
  iProtocolMaxOffset: INT,
  iNetworkByteOrder:  INT,
  iSecurityScheme:    INT,
  dwMessageSize:      DWORD,
  dwProviderReserved: DWORD,
  szProtocol:         [256]u16,
}
WSAPROTOCOLCHAIN :: struct {
  ChainLen:     INT,
  ChainEntries: [7]DWORD,
}

// wave format
WAVE_FORMAT_EXTENSIBLE :: 0xFFFE
WAVE_FORMAT_PCM :: 0x0001
WAVE_FORMAT_IEEE_FLOAT :: 0x0003

WAVEFORMATEX :: struct #packed {
  wFormatTag:      WORD,
  nChannels:       WORD,
  nSamplesPerSec:  DWORD,
  nAvgBytesPerSec: DWORD,
  nBlockAlign:     WORD,
  wBitsPerSample:  WORD,
  cbSize:          WORD,
}
LPCWAVEFORMATEX :: ^WAVEFORMATEX

WAVEFORMATEXTENSIBLE :: struct #packed {
  using Format:  WAVEFORMATEX,
  Samples:       struct #raw_union {
    wValidBitsPerSample: WORD, /* bits of precision  */
    wSamplesPerBlock:    WORD, /* valid if wBitsPerSample==0 */
    wReserved:           WORD, /* If neither applies, set to zero. */
  },
  dwChannelMask: SPEAKER_FLAGS, /* which channels are present in stream  */
  SubFormat:     GUID,
}
SPEAKER_FLAGS :: distinct bit_set[enum {
  FRONT_LEFT            = 0,
  FRONT_RIGHT           = 1,
  FRONT_CENTER          = 2,
  LOW_FREQUENCY         = 3,
  BACK_LEFT             = 4,
  BACK_RIGHT            = 5,
  FRONT_LEFT_OF_CENTER  = 6,
  FRONT_RIGHT_OF_CENTER = 7,
  BACK_CENTER           = 8,
  SIDE_LEFT             = 9,
  SIDE_RIGHT            = 10,
  TOP_CENTER            = 11,
  TOP_FRONT_LEFT        = 12,
  TOP_FRONT_CENTER      = 13,
  TOP_FRONT_RIGHT       = 14,
  TOP_BACK_LEFT         = 15,
  TOP_BACK_CENTER       = 16,
  TOP_BACK_RIGHT        = 17,
  ALL                   = 31,
};DWORD]

// COM library
CLSCTX_INPROC_SERVER :: 0x1
CLSCTX_INPROC_HANDLER :: 0x2
CLSCTX_LOCAL_SERVER :: 0x4
CLSCTX_REMOTE_SERVER :: 0x10
CLSCTX_ALL :: CLSCTX_INPROC_SERVER | CLSCTX_INPROC_HANDLER | CLSCTX_LOCAL_SERVER | CLSCTX_REMOTE_SERVER
COINIT :: enum DWORD {
  MULTITHREADED     = 0,
  APARTMENTTHREADED = 0x2,
  DISABLE_OLE1DDE   = 0x4,
  SPEED_OVER_MEMORY = 0x8,
}
IUnknown :: struct {
  using _iunknown_vtable: ^IUnknown_VTable,
}
IUnknown_VTable :: struct {
  QueryInterface: proc "system" (This: ^IUnknown, riid: REFIID, ppvObject: ^rawptr) -> HRESULT,
  AddRef:         proc "system" (This: ^IUnknown) -> ULONG,
  Release:        proc "system" (This: ^IUnknown) -> ULONG,
}

foreign import Ole32 "system:Ole32.lib"
@(default_calling_convention = "system")
foreign Ole32 {
  CoInitializeEx :: proc(reserved: rawptr = nil, co_init: COINIT = .APARTMENTTHREADED) -> HRESULT ---
  CoCreateInstance :: proc(rclsid: REFCLSID, pUnkOuter: ^IUnknown, dwClsContext: DWORD, riid: REFIID, ppv: ^LPVOID) -> HRESULT ---
}
/* type-safe cast from double pointer to COM ptr output */
com_ptr :: #force_inline proc(ptr: ^^$T) -> ^rawptr {
  return (^rawptr)(ptr)
}

// property store
PROPERTYKEY :: struct {
  fmtid: GUID,
  pid:   DWORD,
}
PROPVARIANT :: struct {
  decVal: DECIMAL,
}
DECIMAL :: struct {
  wReserved: USHORT,
  using _:   struct #raw_union {
    using _:   struct {
      scale, sign: BYTE,
    },
    signscale: USHORT,
  },
  Hi32:      ULONG,
  using _:   struct #raw_union {
    using _: struct {
      Lo32, Mid32: ULONG,
    },
    Lo64:    ULONGLONG,
  },
}
REFPROPERTYKEY :: ^PROPERTYKEY
REFPROPVARIANT :: ^PROPVARIANT

IPropertyStore :: struct #raw_union {
  #subtype IUnknown: IUnknown,
  using Vtbl:        ^IPropertyStoreVtbl,
}
IPropertyStoreVtbl :: struct {
  using IUnknownVtbl: IUnknown_VTable,
  GetCount:           proc "system" (this: ^IPropertyStore, cProps: ^DWORD) -> HRESULT,
  GetAt:              proc "system" (this: ^IPropertyStore, iProp: DWORD, pkey: ^PROPERTYKEY) -> HRESULT,
  GetValue:           proc "system" (this: ^IPropertyStore, key: REFPROPERTYKEY, pv: ^PROPVARIANT) -> HRESULT,
  SetValue:           proc "system" (this: ^IPropertyStore, key: REFPROPERTYKEY, propvar: REFPROPVARIANT) -> HRESULT,
  Commit:             proc "system" (this: ^IPropertyStore) -> HRESULT,
}

// window
PixelFormatFlags :: bit_set[enum {
  DOUBLEBUFFER   = 0,
  DRAW_TO_WINDOW = 2,
  SUPPORT_OPENGL = 5,
};DWORD]
PixelFormatType :: enum BYTE {
  RGBA = 0,
}
PixelFormatLayerType :: enum BYTE {
  MAIN_PLANE = 0,
}
PIXELFORMATDESCRIPTOR :: struct {
  nSize:           WORD,
  nVersion:        WORD,
  dwFlags:         PixelFormatFlags,
  iPixelType:      PixelFormatType,
  cColorBits:      BYTE,
  cRedBits:        BYTE,
  cRedShift:       BYTE,
  cGreenBits:      BYTE,
  cGreenShift:     BYTE,
  cBlueBits:       BYTE,
  cBlueShift:      BYTE,
  cAlphaBits:      BYTE,
  cAlphaShift:     BYTE,
  cAccumBits:      BYTE,
  cAccumRedBits:   BYTE,
  cAccumGreenBits: BYTE,
  cAccumBlueBits:  BYTE,
  cAccumAlphaBits: BYTE,
  cDepthBits:      BYTE,
  cStencilBits:    BYTE,
  cAuxBuffers:     BYTE,
  iLayerType:      PixelFormatLayerType,
  bReserved:       BYTE,
  dwLayerMask:     DWORD,
  dwVisibleMask:   DWORD,
  dwDamageMask:    DWORD,
}
#assert(size_of(PIXELFORMATDESCRIPTOR) == 40)
