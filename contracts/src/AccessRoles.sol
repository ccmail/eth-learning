pragma solidity ^0.8.20;

abstract contract AccessRoles {
    // Simple role-based access control without external deps.
    bytes32 public constant OWNER_ROLE = keccak256("OWNER_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant EXECUTOR_ROLE = keccak256("EXECUTOR_ROLE");

    address public admin;
    mapping(bytes32 => mapping(address => bool)) private _roles;

    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);
    event RoleGranted(bytes32 indexed role, address indexed account, address indexed sender);
    event RoleRevoked(bytes32 indexed role, address indexed account, address indexed sender);

    modifier onlyAdmin() {
        require(msg.sender == admin, "NOT_ADMIN");
        _;
    }

    modifier onlyRole(bytes32 role) {
        require(hasRole(role, msg.sender), "MISSING_ROLE");
        _;
    }

    constructor() {
        admin = msg.sender;
        _grantRole(OWNER_ROLE, msg.sender);
    }

    function setAdmin(address newAdmin) public onlyAdmin {
        require(newAdmin != address(0), "ZERO_ADMIN");
        address old = admin;
        admin = newAdmin;
        emit AdminChanged(old, newAdmin);
    }

    function grantRole(bytes32 role, address account) public onlyAdmin {
        _grantRole(role, account);
    }

    function revokeRole(bytes32 role, address account) public onlyAdmin {
        if (_roles[role][account]) {
            _roles[role][account] = false;
            emit RoleRevoked(role, account, msg.sender);
        }
    }

    function hasRole(bytes32 role, address account) public view returns (bool) {
        return _roles[role][account];
    }

    function _grantRole(bytes32 role, address account) internal {
        require(account != address(0), "ZERO_ACCOUNT");
        if (!_roles[role][account]) {
            _roles[role][account] = true;
            emit RoleGranted(role, account, msg.sender);
        }
    }
}

