// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// @title Simple Voting (เรียนรู้พื้นฐาน)
/// @notice เจ้าหน้าที่สร้างสัญญา กำหนดผู้สมัคร เปิดโหวต ปิดโหวต ผู้ใช้ 1 ที่อยู่โหวตได้ 1 ครั้ง
contract VotingStu {
    // ─── ข้อมูลหลัก ────────────────────────────────────────────────────────────
    address public officialAddress;                 // เจ้าหน้าที่/ผู้สร้างสัญญา
    string[] public candidateList;                  // รายชื่อผู้สมัคร
    mapping(string => uint256) private votes;       // คะแนนของแต่ละผู้สมัคร
    mapping(address => bool) public isVoted;        // บัญชีนี้โหวตแล้วหรือยัง

    // ─── สถานะการเลือกตั้ง ─────────────────────────────────────────────────────
    enum State { Created, Voting, Ended }
    State public state;

    // ─── อีเวนต์ ───────────────────────────────────────────────────────────────
    event VotingStarted();
    event VotingEnded();
    event Voted(address indexed voter, string candidate);

    // ─── ตัวช่วยตรวจสิทธิ์ ────────────────────────────────────────────────────
    modifier onlyOfficial() {
        require(msg.sender == officialAddress, "Only official");
        _;
    }

    modifier inState(State expected) {
        require(state == expected, "Invalid state");
        _;
    }

    // ─── เริ่มต้นสัญญา ────────────────────────────────────────────────────────
    /// @param _candidates รายชื่อผู้สมัครตอนเริ่ม (อย่างน้อย 1 คน)
    constructor(string[] memory _candidates) {
        require(_candidates.length > 0, "No candidates");
        officialAddress = msg.sender;
        candidateList = _candidates; // เก็บรายชื่อ
        state = State.Created;
    }

    // ─── เปลี่ยนสถานะ ─────────────────────────────────────────────────────────
    function startVote() external onlyOfficial inState(State.Created) {
        state = State.Voting;
        emit VotingStarted();
    }

    function endVote() external onlyOfficial inState(State.Voting) {
        state = State.Ended;
        emit VotingEnded();
    }

    // ─── โหวต ──────────────────────────────────────────────────────────────────
    /// @notice โหวตให้ผู้สมัครชื่อ `name` (ต้องสะกดตรงกับที่ตั้งไว้)
    function voteForCandidate(string memory name)
        external
        inState(State.Voting)
    {
        require(!isVoted[msg.sender], "Already voted");
        require(_isValidCandidate(name), "Invalid candidate");

        isVoted[msg.sender] = true;
        votes[name] += 1;
        emit Voted(msg.sender, name);
    }

    // ─── อ่านผล ────────────────────────────────────────────────────────────────
    /// @notice คะแนนของผู้สมัคร `name` (อ่านได้ทุกสถานะเพื่อความง่ายในการเรียนรู้)
    function totalVotesFor(string memory name) external view returns (uint256) {
        require(_isValidCandidate(name), "Invalid candidate");
        return votes[name];
    }

    /// @notice จำนวนผู้สมัครทั้งหมด (เผื่อ frontend loop)
    function candidatesCount() external view returns (uint256) {
        return candidateList.length;
    }

    // ─── ฟังก์ชันภายใน ────────────────────────────────────────────────────────
    function _isValidCandidate(string memory name) internal view returns (bool) {
        for (uint256 i = 0; i < candidateList.length; i++) {
            // เปรียบเทียบ string ด้วย keccak256
            if (keccak256(bytes(candidateList[i])) == keccak256(bytes(name))) {
                return true;
            }
        }
        return false;
    }
}
